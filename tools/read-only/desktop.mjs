import { createReadOnlyClient, validateSnapshot } from "./x98-read-only-client.mjs";
import snapshot from "./x98-read-only-snapshot.mjs";

let bytes = validateSnapshot(snapshot);
const fs = window.require("fs");
const nodePath = window.require("path");
const appPath = window.require("@electron/remote").app.getAppPath();
const auditPath = nodePath.join(appPath, "x98-read-only-evidence.json");
const updatePath = nodePath.join(appPath, "x98-read-only-update.json");
const state = { source: snapshot.source, transportMode: "snapshot-only", rendererPid: window.require("process").pid, revision: 0 };
let scheduled = false;
let writeTimer;
let appliedSnapshot = snapshot;
let seenRevision = 0;
let refreshing = false;

function save() {
    clearTimeout(writeTimer);
    writeTimer = setTimeout(() => fs.writeFileSync(auditPath, JSON.stringify(state, null, 2)), 250);
}

const banner = document.createElement("div");
const status = document.createElement("span");
status.setAttribute("role", "status");
const label = snapshot.source === "physical"
    ? "Homologação somente leitura · Captura USB desta sessão"
    : "Homologação somente leitura · Dados simulados";
status.textContent = label;
banner.style.cssText = "position:fixed;right:16px;bottom:12px;z-index:9999;margin:0;padding:8px 12px;" +
    "border-radius:6px;background:#17191b;color:#ffdc38;font:13px system-ui";
const button = document.createElement("button");
button.type = "button";
button.textContent = "Verificar nova captura";
button.style.cssText = "margin-left:10px;padding:4px 8px;border:1px solid #ffdc38;border-radius:4px;background:#17191b;color:#ffdc38";
button.disabled = true;
banner.append(status, button);
document.body.append(banner);

const bridge = createReadOnlyClient(snapshot, transport => {
    state.transport = transport;
    save();
});
export const readOnlyClient = bridge.client;

async function verifyReadback(driver) {
    const device = driver.dev;
    if (driver.dj.deviceType.version?.usb !== 0x0502) throw new Error("O firmware exibido divergiu da captura.");
    const active = await device.getCurrentProfile();
    if (active !== bytes.get("active")[1]) throw new Error("O driver leu um slot ativo diferente da captura.");
    const profiles = [];
    for (let slot = 0; slot < 4; slot++) {
        const layers = [];
        for (let layer = 0; layer < 4; layer++) {
            const mapping = await device._getKeyMatrix(slot, layer);
            if (!mapping || mapping.length !== 512) throw new Error("O driver não retornou a matriz inteira.");
            for (let page = 0; page < 8; page++) {
                const expected = bytes.get(`map:${slot}:${layer}:${page}`);
                if (expected.some((value, index) => value !== mapping[page * 64 + index])) {
                    throw new Error(`Mapeamento do slot ${slot + 1}, camada ${layer + 1}, divergiu da captura.`);
                }
            }
            layers.push(mapping.filter((value, index) => index % 4 === 0 &&
                mapping.slice(index, index + 4).some(byte => byte !== 0)).length);
        }
        profiles.push({ slot: slot + 1, mappedPositionsByLayer: layers });
    }
    const he = (await device.getMultiMagnetismInfo()).filter(key => key.original !== 0);
    const rgb = await device.getLightSetting();
    const rgbData = bytes.get("lighting");
    if (he.length !== 102 || !rgb || rgb.type !== device.LightList[rgbData[1]] ||
        rgb.bright !== rgbData[3] || rgb.speed !== device.MAXSPEED - rgbData[2] || rgb.option !== (rgbData[4] >> 4)) {
        throw new Error("O driver não confirmou as 102 teclas magnéticas ou o efeito RGB.");
    }
    const expectedRapidTrigger = device.defaultMatrix.reduce((total, byte, offset, matrix) => {
        if (offset % 4 !== 0 || !matrix.slice(offset, offset + 4).some(Boolean)) return total;
        const position = offset / 4;
        const page = bytes.get(`he:7:${Math.floor(position / 64)}`);
        return total + Number((page[position % 64] & 128) !== 0);
    }, 0);
    const rapidTrigger = he.filter(key => key.fire);
    if (rapidTrigger.length !== expectedRapidTrigger) throw new Error("Rapid Trigger divergiu da matriz magnética.");
    const scale = device.get磁轴行程步进倍数();
    const travel = (column, position) => {
        const offset = (position % 32) * 2;
        const data = bytes.get(`he:${column}:${Math.floor(position / 32)}`);
        return (data[offset] | data[offset + 1] << 8) / scale;
    };
    for (const key of he) {
        const position = device.findIndexInDefaultMatrix(key.original, key.index);
        if (!Number.isInteger(position) || position < 0 || position > 127) throw new Error("Posição magnética inválida.");
        if ((key.option === "normal" || key.option === "snap") &&
            (key.travel !== travel(0, position) || key.liftTravel !== travel(1, position))) {
            throw new Error("Atuação ou soltura divergiu em uma tecla.");
        }
        if (key.fire && (key.firePressTravel !== travel(2, position) || key.fireLiftTravel !== travel(3, position))) {
            throw new Error("Pressão ou soltura do Rapid Trigger divergiu em uma tecla.");
        }
    }
    return { summary: {
        recognizedModel: driver.dj.deviceType.id,
        firmwareUsb: driver.dj.deviceType.version?.usb,
        activeSlot: active + 1,
        profiles,
        heKeys: he.length,
        actuationMm: [...new Set(he.filter(key => key.option === "normal" || key.option === "snap").map(key => key.travel))],
        releaseMm: [...new Set(he.filter(key => key.option === "normal" || key.option === "snap").map(key => key.liftTravel))],
        rapidTriggerKeys: rapidTrigger.length,
        rapidTriggerPressMm: [...new Set(rapidTrigger.map(key => key.firePressTravel))],
        rapidTriggerReleaseMm: [...new Set(rapidTrigger.map(key => key.fireLiftTravel))],
        rgb: { effect: rgb.type, brightness: rgb.bright, speed: rgb.speed, pattern: rgb.option }
    }, he, rgb };
}

export function verifyReadOnlyDesktop(driver, apply) {
    if (scheduled || driver?.dj?.deviceType?.id !== 2964 || !driver.dj.isOnline) return;
    scheduled = true;
    state.recognized = true;
    save();
    async function refresh(force = false) {
        if (refreshing) return;
        let update;
        try {
            const text = fs.readFileSync(updatePath, "utf8");
            update = JSON.parse(text);
            if (!Number.isSafeInteger(update.revision) || update.revision < 1) throw new Error("Revisão de leitura inválida.");
            if (update.revision <= seenRevision) update = undefined;
        } catch (error) {
            if (error.code !== "ENOENT") {
                if (force) status.textContent = "Captura indisponível. Exibindo a última leitura confirmada.";
                state.updateError = String(error?.message ?? error);
                save();
                return;
            }
        }
        if (!update && state.result) {
            if (force) status.textContent = "Aguardando nova captura USB · Última leitura mantida";
            return;
        }
        refreshing = true;
        button.disabled = true;
        status.textContent = "Conferindo leitura…";
        try {
            if (update) {
                seenRevision = update.revision;
                const nextBytes = validateSnapshot(update.snapshot);
                bridge.replace(update.snapshot, update.revision);
                bytes = nextBytes;
            }
            const { summary, he, rgb } = await verifyReadback(driver);
            await apply(driver, summary.activeSlot - 1, he, rgb);
            if (update) appliedSnapshot = update.snapshot;
            state.result = summary;
            state.revision = update?.revision ?? 0;
            state.refreshes = (state.refreshes ?? 0) + Number(!!update);
            delete state.updateError;
            status.textContent = label + (update ? ` · Leitura atualizada (${update.revision})` : " · Dados conferidos");
        } catch (error) {
            bytes = validateSnapshot(appliedSnapshot);
            bridge.replace(appliedSnapshot, state.revision);
            state.updateError = String(error?.message ?? error);
            status.textContent = state.result ? "Atualização incompleta · Última leitura mantida" : "Conferência incompleta";
        } finally {
            refreshing = false;
            button.disabled = false;
            save();
        }
    }
    button.addEventListener("click", () => void refresh(true));
    setTimeout(() => {
        void refresh();
        setInterval(() => void refresh(), 1000);
    }, 2500);
}
