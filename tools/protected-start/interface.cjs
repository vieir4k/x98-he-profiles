"use strict";
const fs = require("node:fs");
const path = require("node:path");

const scheme = "x98-check";
const origin = scheme + "://interface";
const index = origin + "/index.html";
const mimeTypes = {
    ".html": "text/html", ".css": "text/css", ".js": "text/javascript", ".mjs": "text/javascript",
    ".png": "image/png", ".gif": "image/gif", ".svg": "image/svg+xml",
    ".ttf": "font/ttf", ".otf": "font/otf"
};
const policy = "default-src 'none'; script-src 'self'; style-src 'self' 'unsafe-inline'; "
    + "img-src 'self' data:; font-src 'self' data:; connect-src 'none'; "
    + "form-action 'none'; base-uri 'none'; frame-src 'none'; worker-src 'none'; object-src 'none'";

function createInterfaceAssets(root) {
    const assets = new Map();
    function addDirectory(directory) {
        for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
            const file = path.join(directory, entry.name);
            if (entry.isDirectory()) {
                addDirectory(file);
                continue;
            }
            const mimeType = mimeTypes[path.extname(entry.name)];
            if (!entry.isFile() || !mimeType) throw new Error("Conteúdo inesperado na interface isolada.");
            const relative = path.relative(root, file).split(path.sep).map(encodeURIComponent).join("/");
            if (mimeType === "text/html" && relative !== "index.html") throw new Error("Entrada HTML inesperada.");
            assets.set(origin + "/" + relative, { file, mimeType });
        }
    }
    if (!fs.lstatSync(root).isDirectory()) throw new Error("Cópia da interface inválida.");
    addDirectory(root);
    if (!assets.has(index)) throw new Error("Entrada da interface indisponível.");
    return assets;
}

function registerInterface(session, root) {
    const assets = createInterfaceAssets(root);
    const registered = session.protocol.registerBufferProtocol(scheme, (request, reply) => {
        const asset = assets.get(request.url);
        if (!asset || request.method !== "GET") return reply({ error: -10 });
        const data = fs.readFileSync(asset.file);
        if (request.url !== index) return reply({ mimeType: asset.mimeType, data });
        const html = data.toString("utf8");
        const protectedHtml = html.replace(/<head>/i, '$&<meta http-equiv="Content-Security-Policy" content="' + policy + '">');
        if (protectedHtml === html) return reply({ error: -10 });
        reply({ mimeType: asset.mimeType, charset: "UTF-8", data: Buffer.from(protectedHtml) });
    });
    if (!registered) throw new Error("Não foi possível registrar a origem local da interface.");
    return { url: index, allowsResource: url => assets.has(url) };
}

async function inspectInterface(contents) {
    return contents.executeJavaScript(`(async () => {
        const deadline = Date.now() + 5000;
        while (!document.querySelector("#app")?.firstElementChild && Date.now() < deadline) {
            await new Promise(resolve => setTimeout(resolve, 50));
        }
        const children = document.querySelector("#app")?.childElementCount ?? 0;
        const permittedDevices = navigator.hid ? (await navigator.hid.getDevices()).length : null;
        const navigation = performance.getEntriesByType("navigation")[0];
        return {
            children, secureContext: window.isSecureContext, webHidAvailable: !!navigator.hid,
            permittedDevices, nodeBridgePresent: typeof window.require !== "undefined"
                || typeof window.process !== "undefined",
            domContentLoadedMs: navigation ? Math.round(navigation.domContentLoadedEventEnd) : null
        };
    })()`);
}

module.exports = { scheme, registerInterface, inspectInterface };
