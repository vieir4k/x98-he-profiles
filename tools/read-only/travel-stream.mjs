const reserved = new Set([10,23,29,35,47,53,75,78,88,96,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127]);
const validCount = value => Number.isInteger(value) && value >= 0 && value <= 1200;
const staleMs = 1750;

// The renderer consumes a coherent set of positions. Some firmware reports only
// one physical position at a time. Keep the other positions until they change.
export function createTravelStream({slot, actuation, model, firmware, source}) {
    if (model !== 2964 || firmware !== 0x0502 || !["physical", "synthetic"].includes(source) ||
        !Number.isInteger(slot) || slot < 0 || slot > 3 || !Array.isArray(actuation) ||
        actuation.length !== 128 || !actuation.every(validCount)) throw new Error("Perfil magnético incompatível.");
    const live = Array(128).fill(0);
    const held = new Map();
    const stale = new Set();
    const points = actuation.slice();
    let last = -1;
    let lastFrame = -1;
    let dirty = false;
    return {
        accept({Milliseconds, Position, Counts} = {}) {
            if (!Number.isInteger(Milliseconds) || Milliseconds < last || Milliseconds < 0 || Milliseconds > 125000 ||
                !Number.isInteger(Position) || Position < 0 || Position > 127 || reserved.has(Position) || !validCount(Counts)) return false;
            last = Milliseconds;
            stale.delete(Position);
            if (Counts) held.set(Position, Milliseconds);
            else held.delete(Position);
            live[Position] = Counts;
            dirty = true;
            return true;
        },
        flush(now = last) {
            const time = Math.max(last, Math.min(125000, Math.floor(now)));
            for (const [position, observed] of held) {
                if (time - observed < staleMs) continue;
                held.delete(position);
                stale.add(position);
                live[position] = 0;
                dirty = true;
            }
            if (!dirty) return null;
            dirty = false;
            lastFrame = Math.max(time,lastFrame+1);
            return {schema: 1, model, firmware, slot, source, acquisition: "stream", actuation: points.slice(),
                live: live.slice(), stale: [...stale], ms: lastFrame};
        },
        reset() {
            last = -1;
            lastFrame = -1;
            dirty = false;
            live.fill(0);
            held.clear();
            stale.clear();
        }
    };
}
