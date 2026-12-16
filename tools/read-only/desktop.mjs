import { createReadOnlyClient, validateSnapshot } from "./x98-read-only-client.mjs";
import snapshot from "./x98-read-only-snapshot.mjs";

const bytes = validateSnapshot(snapshot);
const fs = window.require("fs");
const nodePath = window.require("path");
const appPath = window.require("@electron/remote").app.getAppPath();
const auditPath = nodePath.join(appPath, "x98-read-only-evidence.json");
const state = { source: snapshot.source, usbRequestsByDesktop: 0 };
let scheduled = false;
let writeTimer;

function save() {
    clearTimeout(writeTimer);
    writeTimer = setTimeout(() => fs.writeFileSync(auditPath, JSON.stringify(state, null, 2)), 250);
}

const banner = document.createElement("p");
banner.textContent = snapshot.source === "physical"
    ? "Homologação somente leitura · Captura USB desta sessão"
    : "Homologação somente leitura · Dados simulados";
banner.style.cssText = "position:fixed;right:16px;bottom:12px;z-index:9999;margin:0;padding:8px 12px;" +
    "border-radius:6px;background:#17191b;color:#ffdc38;font:13px system-ui;pointer-events:none";
document.body.append(banner);

export const readOnlyClient = createReadOnlyClient(snapshot, transport => {
    state.transport = transport;
    save();
});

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
    return {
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
    };
}

export function verifyReadOnlyDesktop(driver) {
    if (scheduled || driver?.dj?.deviceType?.id !== 2964 || !driver.dj.isOnline) return;
    scheduled = true;
    state.recognized = true;
    save();
    setTimeout(async () => {
        try {
            state.result = await verifyReadback(driver);
            banner.textContent += " · Dados conferidos";
        } catch (error) {
            state.error = String(error?.message ?? error);
            banner.textContent += " · Conferência incompleta";
        }
        save();
    }, 2500);
}
