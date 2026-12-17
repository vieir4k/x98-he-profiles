"use strict";

// The default entry uses a static notice with no OEM application code.
const notice = 'data:text/html;charset=utf-8,' + encodeURIComponent(
    '<!doctype html><html lang="pt-BR"><meta charset="utf-8">' +
    '<meta http-equiv="Content-Security-Policy" content="default-src \'none\'; base-uri \'none\'; form-action \'none\'; frame-src \'none\'">' +
    '<title>Homologação X98 HE</title><main><h1>Inicialização protegida</h1>' +
    '<p>O driver do fabricante e o acesso ao teclado estão desativados nesta sessão.</p></main></html>'
);

function configureSession(session, allowsResource = url => url === notice) {
    // Validate first so a missing Electron API cannot leave a partially protected window.
    for (const name of ["setDevicePermissionHandler", "setPermissionCheckHandler", "setPermissionRequestHandler", "on"]) {
        if (typeof session?.[name] !== "function") throw new Error("API de isolamento indisponível: " + name);
    }
    if (typeof session.webRequest?.onBeforeRequest !== "function") throw new Error("Bloqueio de rede indisponível.");
    session.setDevicePermissionHandler(() => false);
    session.setPermissionCheckHandler(() => false);
    session.setPermissionRequestHandler((_webContents, _permission, reply) => reply(false));
    for (const event of ["select-hid-device", "select-usb-device", "select-serial-port", "select-bluetooth-device"]) {
        session.on(event, (cancelable, _details, _contents, reply) => {
            cancelable.preventDefault();
            if (typeof reply === "function") reply("");
        });
    }
    session.webRequest.onBeforeRequest((details, reply) => reply({ cancel: !allowsResource(details.url) }));
}

async function openProtectedWindow({ BrowserWindow, session, show = false, url = notice, allowsResource,
    width = 660, height = 290, preload }) {
    configureSession(session, allowsResource);
    const window = new BrowserWindow({
        width, height, show,
        webPreferences: {
            session, sandbox: true, contextIsolation: true,
            nodeIntegration: false, nodeIntegrationInSubFrames: false, webviewTag: false, preload
        }
    });
    const contents = window.webContents;
    contents.setWindowOpenHandler(() => ({ action: "deny" }));
    for (const event of ["will-navigate", "will-redirect", "will-attach-webview"]) {
        contents.on(event, evt => evt.preventDefault());
    }
    contents.on("select-bluetooth-device", (event, _devices, callback) => {
        event.preventDefault();
        callback("");
    });
    await window.loadURL(url);
    return window;
}

module.exports = { configureSession, openProtectedWindow, notice };
