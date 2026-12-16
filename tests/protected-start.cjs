"use strict";
const assert = require("node:assert/strict");
const { openProtectedWindow, notice } = require("../tools/protected-start/guard.cjs");

async function run() {
    const gates = {};
    const calls = [];
    const session = {
        setDevicePermissionHandler(callback) { gates.device = callback; calls.push("device"); },
        setPermissionCheckHandler(callback) { gates.permission = callback; calls.push("permission"); },
        setPermissionRequestHandler(callback) { gates.request = callback; calls.push("request"); },
        on(event, callback) { gates[event] = callback; },
        webRequest: { onBeforeRequest(callback) { gates.network = callback; calls.push("network"); } }
    };
    let prefs;
    class Window {
        constructor(options) {
            calls.push("window");
            prefs = options.webPreferences;
            this.webContents = {
                setWindowOpenHandler(callback) { gates.popup = callback; },
                on(event, callback) { gates["web:" + event] = callback; }
            };
        }
        async loadURL(url) {
            assert.equal(url, notice);
            calls.push("load");
        }
    }
    await assert.rejects(openProtectedWindow({ BrowserWindow: Window, session: {} }), /indisponível/);
    assert.deepEqual(calls, []);
    await openProtectedWindow({ BrowserWindow: Window, session });
    assert.deepEqual(calls, ["device", "permission", "request", "network", "window", "load"]);
    assert.equal(prefs.sandbox, true);
    assert.equal(prefs.contextIsolation, true);
    assert.equal(prefs.nodeIntegration, false);
    assert.equal(prefs.webviewTag, false);
    for (const deviceType of ["hid", "usb", "serial", "bluetooth"]) {
        assert.equal(gates.device({ deviceType }), false);
        assert.equal(gates.permission(null, deviceType), false);
        gates.request(null, deviceType, result => assert.equal(result, false));
    }
    for (const deviceType of ["hid-device", "usb-device", "serial-port"]) {
        let canceled = false;
        gates["select-" + deviceType]({ preventDefault() { canceled = true; } }, {}, {}, id => assert.equal(id, ""));
        assert(canceled);
    }
    gates.network({ url: notice }, result => assert.equal(result.cancel, false));
    for (const url of ["http://127.0.0.1:3814", "https://example.invalid", "file:///dist/index.html"]) {
        gates.network({ url }, result => assert.equal(result.cancel, true));
    }
    assert.deepEqual(gates.popup({}), { action: "deny" });
    for (const event of ["will-navigate", "will-redirect", "will-attach-webview"]) {
        let canceled = false;
        gates["web:" + event]({ preventDefault() { canceled = true; } });
        assert(canceled);
    }
    assert(!/<script|<iframe|<webview/i.test(decodeURIComponent(notice)));
    console.log("PASS barreira antes da janela, cancelamento de dispositivos, rede e navegação, sem carregar driver OEM.");
}
run().catch(error => { console.error(error); process.exitCode = 1; });
