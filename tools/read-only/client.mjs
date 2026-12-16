const address = "x98-read-only-snapshot";
const device = Object.freeze({ id: 2964, vid: 0x3151, pid: 0x5029, path: address, devType: 0, isOnline: true });
const pageCounts = new Map([[7, 2], [0, 4], [1, 4], [2, 4], [3, 4], [6, 4], [9, 2], [251, 2], [252, 2]]);

export function snapshotKeys() {
    const keys = ["identity", "active", "lighting"];
    for (let slot = 0; slot < 4; slot++) {
        for (let layer = 0; layer < 4; layer++) {
            for (let page = 0; page < 8; page++) keys.push(`map:${slot}:${layer}:${page}`);
        }
    }
    for (const [column, count] of pageCounts) {
        for (let page = 0; page < count; page++) keys.push(`he:${column}:${page}`);
    }
    return keys;
}

function decodeHex(hex) {
    if (typeof hex !== "string" || !/^[a-f0-9]{128}$/i.test(hex)) throw new Error("Página inválida no snapshot.");
    return Uint8Array.from(hex.match(/../g), value => Number.parseInt(value, 16));
}

export function validateSnapshot(snapshot) {
    const keys = snapshotKeys();
    if (!["physical", "synthetic"].includes(snapshot?.source) || snapshot.schema !== 1 ||
        !snapshot.pages || Object.keys(snapshot.pages).length !== keys.length) throw new Error("Snapshot incompleto.");
    const bytes = new Map(keys.map(key => [key, decodeHex(snapshot.pages[key])]));
    const identity = bytes.get("identity");
    const active = bytes.get("active");
    const lighting = bytes.get("lighting");
    if (identity[0] !== 143 || new DataView(identity.buffer).getUint32(1, true) !== device.id ||
        identity[7] !== 2 || identity[8] !== 5 || active[0] !== 132 || active[1] > 3 ||
        lighting[0] !== 135 || lighting[1] > 25) throw new Error("Identidade, slot ou RGB inválidos.");
    const completeBudget = 2 * (keys.length - 1) + 3;
    if (snapshot.source === "physical" && snapshot.requests !== completeBudget && snapshot.requests !== completeBudget + 9) {
        throw new Error("A captura física não tem as verificações esperadas.");
    }
    return bytes;
}

function requestKey(message) {
    if (!(message instanceof Uint8Array)) return null;
    const [command, first, second, third, fourth] = message;
    if (command === 143 && (message.length === 1 || message.length === 64) &&
        message.subarray(1).every(value => value === 0)) return "identity";
    if (command === 132 && message.length === 64 && (first === 0 || first === 255) &&
        message.subarray(2).every(value => value === 0)) return "active";
    if (command === 135 && message.length === 64 && message.subarray(1).every(value => value === 0)) return "lighting";
    if (command === 138 && message.length === 64 && first < 4 && second === 255 && third < 8 && fourth < 4 &&
        message.subarray(5).every(value => value === 0)) return `map:${first}:${fourth}:${third}`;
    if (command === 229 && message.length === 8 && second === 1 && third < (pageCounts.get(first) ?? 0) &&
        message.subarray(4).every(value => value === 0)) return `he:${first}:${third}`;
    return null;
}

function stream(value) {
    return {responses: {
        onMessage(callback) { if (value) queueMicrotask(() => callback(value)); },
        onError() {}
    }};
}

export function createReadOnlyClient(snapshot, audit = () => {}) {
    let captured = validateSnapshot(snapshot);
    const stats = {announced: false, reads: {}, denied: {}, source: snapshot.source, revision: 0};
    const publish = () => audit(structuredClone(stats));
    let pending;
    const ok = (data = {}) => ({response: {err: "", ...data}});
    const denied = method => {
        stats.denied[method] = (stats.denied[method] ?? 0) + 1;
        publish();
        return {response: {err: "Operação indisponível na sessão somente leitura."}};
    };
    const client = new Proxy({
        async getVersion() { return ok({baseVersion: "215", timeStamp: "x98-read-only"}); },
        watchDevList() {
            stats.announced = true;
            publish();
            return stream({devList: [{oneofDev: {oneofKind: "dev", dev: device}}]});
        },
        watchVender() { return stream(); },
        watchSystemInfo() { return stream(); },
        async sendMsg({devicePath, msg}) {
            if (devicePath !== address || pending) return denied("transport");
            const key = requestKey(msg);
            if (!key) return denied(`report:${Number.isInteger(msg?.[0]) ? msg[0] : "invalid"}${msg?.[0] === 229 ? ":" + msg[1] : ""}`);
            pending = {key, bytes: captured.get(key), revision: stats.revision};
            return ok();
        },
        async readMsg({devicePath}) {
            if (devicePath !== address || !pending) return denied("empty");
            const {key, bytes, revision} = pending;
            pending = undefined;
            if (revision === stats.revision) stats.reads[key] = (stats.reads[key] ?? 0) + 1;
            publish();
            return ok({msg: bytes.slice()});
        }
    }, {
        get(target, name) {
            if (typeof name !== "string" || name === "then") return undefined;
            if (Object.hasOwn(target, name)) return target[name];
            return async () => denied(name);
        }
    });
    return {
        client,
        replace(next, revision) {
            if (next?.source !== stats.source || !Number.isSafeInteger(revision) || revision < 0) {
                throw new Error("Origem ou revisão da atualização inválida.");
            }
            captured = validateSnapshot(next);
            stats.revision = revision;
            stats.reads = {};
            publish();
        }
    };
}
