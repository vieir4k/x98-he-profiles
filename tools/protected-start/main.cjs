"use strict";
const fs = require("node:fs");
const path = require("node:path");
const { app, BrowserWindow, protocol, session } = require("electron");
const { openProtectedWindow, notice } = require("./guard.cjs");
const { scheme, registerInterface, inspectInterface } = require("./interface.cjs");

// The isolated launcher creates this directory alongside its private Electron runtime.
if (path.basename(process.execPath).toLowerCase() !== "x98 protected start.exe") {
    throw new Error("Use o executável isolado da homologação.");
}
const root = path.dirname(process.execPath);
const rendererRoot = path.join(__dirname, "renderer");
const interfaceRequested = fs.existsSync(rendererRoot);
if (interfaceRequested) {
    protocol.registerSchemesAsPrivileged([{ scheme, privileges: { standard: true, secure: true, supportFetchAPI: true } }]);
}
const data = path.join(root, "protected-data");
fs.mkdirSync(data, { recursive: true });
const started = performance.now();
app.setPath("userData", data);
app.setPath("sessionData", data);
app.disableHardwareAcceleration();
let window;
app.whenReady().then(async () => {
    const isolated = session.fromPartition("x98-protected", { cache: false });
    const page = interfaceRequested ? registerInterface(isolated, rendererRoot) : { url: notice };
    window = await openProtectedWindow({ BrowserWindow, session: isolated, ...page });
    const preferences = window.webContents.getLastWebPreferences();
    if (!preferences.sandbox || !preferences.contextIsolation || preferences.nodeIntegration
        || window.webContents.getURL() !== page.url) throw new Error("A inicialização não atendeu ao isolamento.");
    const ui = interfaceRequested ? await inspectInterface(window.webContents) : null;
    if (ui && (!ui.children || !ui.secureContext || !ui.webHidAvailable || ui.permittedDevices !== 0 || ui.nodeBridgePresent)) {
        throw new Error("A interface protegida não atendeu às verificações: " + JSON.stringify(ui));
    }
    const report = {
        protectedWindowLoaded: true, sandbox: true, contextIsolation: true, nodeIntegration: false,
        normalDriverLoaded: false, devicePermission: "deny", deviceSelection: "deny",
        vendorHelperPresentInBundle: false, hidQueries: 0, electron: process.versions.electron,
        readyMs: Math.round(performance.now() - started), isolatedInterface: ui
    };
    fs.writeFileSync(path.join(root, "protected-start-result.json"), JSON.stringify(report, null, 2), { flag: "wx" });
    app.quit();
}).catch(error => {
    fs.writeFileSync(path.join(root, "protected-start-error.txt"), String(error), { flag: "wx" });
    app.exit(1);
});
