"use strict";
const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { openProtectedWindow, notice } = require("../tools/protected-start/guard.cjs");
const { registerInterface } = require("../tools/protected-start/interface.cjs");

function verifyInterfaceProtocol() {
    const directory = fs.mkdtempSync(path.join(os.tmpdir(), "x98-interface-test-"));
    const index = path.join(directory, "index.html");
    const asset = path.join(directory, "perfis.mjs");
    const entry = "x98-check://interface/index.html";
    const script = "x98-check://interface/perfis.mjs";
    try {
        fs.writeFileSync(index, '<html><head></head><body><script type="module" src="perfis.mjs"></script></body></html>');
        fs.writeFileSync(asset, "export const ready = true;");
        let requestHandler;
        const session = {
            protocol: {
                registerBufferProtocol(scheme, callback) {
                    assert.equal(scheme, "x98-check");
                    requestHandler = callback;
                    return true;
                }
            }
        };
        const route = registerInterface(session, directory);
        assert.equal(route.url, entry);
        assert(route.allowsResource(entry));
        assert(route.allowsResource(script));
        const respond = (url, method = "GET") => {
            let response;
            requestHandler({ url, method }, value => { response = value; });
            return response;
        };
        assert.match(respond(entry).data.toString(), /<head><meta .*connect-src 'none'.*worker-src 'none'/);
        assert.equal(respond(script).data.toString(), "export const ready = true;");
        assert.equal(respond(script, "POST").error, -10);
        for (const url of ["http://127.0.0.1:3814", "file:///resources/app/iot_driver.exe",
            "x98-check://interface/%2e%2e/guard.cjs", "x98-check://interface/perfis.mjs?other"]) {
            assert(!route.allowsResource(url));
            assert.equal(respond(url).error, -10);
        }
        fs.writeFileSync(index, "<body>Sem cabeçalho</body>");
        assert.equal(respond(entry).error, -10);
    } finally {
        fs.unlinkSync(index);
        fs.unlinkSync(asset);
        fs.rmdirSync(directory);
    }
}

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
    verifyInterfaceProtocol();
    console.log("PASS isolamento antes da janela, bloqueio de acesso e protocolo local dos arquivos da interface.");
}
run().catch(error => { console.error(error); process.exitCode = 1; });
