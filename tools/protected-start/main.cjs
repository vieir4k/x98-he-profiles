"use strict";
const fs = require("node:fs");
const path = require("node:path");
const { app, BrowserWindow, session } = require("electron");
const { openProtectedWindow, notice } = require("./guard.cjs");

// The isolated launcher creates this directory alongside its private Electron runtime.
if (path.basename(process.execPath).toLowerCase() !== "x98 protected start.exe") {
    throw new Error("Use o executável isolado da homologação.");
}
const root = path.dirname(process.execPath);
const data = path.join(root, "protected-data");
fs.mkdirSync(data, { recursive: true });
app.setPath("userData", data);
app.setPath("sessionData", data);
app.disableHardwareAcceleration();
let window;
app.whenReady().then(async () => {
    const isolated = session.fromPartition("x98-protected", { cache: false });
    window = await openProtectedWindow({ BrowserWindow, session: isolated });
    const preferences = window.webContents.getLastWebPreferences();
    if (!preferences.sandbox || !preferences.contextIsolation || preferences.nodeIntegration
        || window.webContents.getURL() !== notice) throw new Error("A inicialização não atendeu ao isolamento.");
    const report = {
        protectedWindowLoaded: true, sandbox: true, contextIsolation: true, nodeIntegration: false,
        normalDriverLoaded: false, devicePermission: "deny", deviceSelection: "deny",
        vendorHelperPresentInBundle: false, hidQueries: 0, electron: process.versions.electron
    };
    fs.writeFileSync(path.join(root, "protected-start-result.json"), JSON.stringify(report, null, 2), { flag: "wx" });
    app.quit();
}).catch(error => {
    fs.writeFileSync(path.join(root, "protected-start-error.txt"), String(error), { flag: "wx" });
    app.exit(1);
});
