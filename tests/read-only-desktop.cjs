"use strict";
const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");

(async () => {
    const { createReadOnlyClient, snapshotKeys, validateSnapshot } = await import("../tools/read-only/client.mjs");
    const identity = Buffer.alloc(64);
    identity[0] = 143;
    identity.writeUInt32LE(2964, 1);
    identity.writeUInt16LE(0x0502, 7);
    const active = Buffer.alloc(64);
    active.set([132, 2]);
    const lighting = Buffer.alloc(64);
    lighting.set([135, 13, 4, 4]);
    const pages = Object.fromEntries(snapshotKeys().map(key => [key, Buffer.alloc(64).toString("hex")]));
    pages.identity = identity.toString("hex");
    pages.active = active.toString("hex");
    pages.lighting = lighting.toString("hex");
    const snapshot = { source: "physical", schema: 1, requests: 319, pages };
    validateSnapshot(snapshot);
    assert.throws(() => validateSnapshot({ ...snapshot, requests: 318 }), /verificações/);
    const missing = { ...pages };
    delete missing["he:6:0"];
    assert.throws(() => validateSnapshot({ ...snapshot, pages: missing }), /incompleto/);
    assert.throws(() => validateSnapshot({ ...snapshot, pages: {...pages, active: "00".repeat(64)} }), /inválido/);

    let summary;
    const bridge = createReadOnlyClient(snapshot, event => { summary = event; });
    const { client } = bridge;
    const devicePath = (await new Promise(resolve => client.watchDevList().responses.onMessage(resolve)))
        .devList[0].oneofDev.dev.path;
    assert.equal(summary.announced, true);

    const send = (...bytes) => client.sendMsg({devicePath, msg: Uint8Array.from(bytes)});
    const read = () => client.readMsg({devicePath});
    for (let command = 0; command < 256; command++) {
        if (command === 143) continue;
        assert((await send(command)).response.err, "unknown opcode was permitted");
    }
    const editorWrites = new Map([
        ["factory reset",1],["polling rate",3],["slot selection",4],["debounce",6],["lighting",7],
        ["keyboard options",9],["key mapping",10],["macro assignment",11],["per-key RGB",12],
        ["Fn mapping",16],["sleep timer",17],["calibration",28],["magnetic settings",101]
    ]);
    for (const [editor,command] of editorWrites) {
        for (const length of [8,64]) {
            const msg = new Uint8Array(length);
            msg.set([command,1,2,3]);
            assert((await client.sendMsg({devicePath,msg})).response.err,editor+" write passed the read-only bridge");
            assert((await read()).response.err,editor+" write created a pending reply");
        }
    }
    assert((await client.sendRawFeature({ devicePath })).response.err);
    assert((await client.setLightType({ devicePath })).response.err);
    assert((await client.upgradeOTAGATT({ devicePath })).response.err);
    assert((await client.cleanDev({ devicePath })).response.err);
    assert((await send(229, 249, 1, 0, 0, 0, 0, 0)).response.err);
    assert((await send(229, 251, 1, 2, 0, 0, 0, 0)).response.err);
    assert((await send(229, 251, 1, 1, 0, 1, 0, 0)).response.err);
    assert((await client.sendMsg({devicePath: "different", msg: Uint8Array.of(143)})).response.err);
    assert((await read()).response.err);

    assert.equal((await send(143)).response.err, "");
    assert((await send(131)).response.err);
    assert.deepEqual(Buffer.from((await read()).response.msg), identity);
    const activeRequest = new Uint8Array(64);
    activeRequest.set([132, 0]);
    assert.equal((await client.sendMsg({devicePath, msg: activeRequest})).response.err, "");
    assert.deepEqual(Buffer.from((await read()).response.msg), active);
    activeRequest[1] = 2;
    assert((await client.sendMsg({devicePath, msg: activeRequest})).response.err);
    const mapRequest = new Uint8Array(64);
    mapRequest.set([138, 3, 255, 7, 3]);
    assert.equal((await client.sendMsg({devicePath, msg: mapRequest})).response.err, "");
    const accepted = (await read()).response.msg;
    accepted[0] = 255;
    await client.sendMsg({devicePath, msg: mapRequest});
    assert.equal((await read()).response.msg[0], 0, "snapshot can be mutated through a reply");
    assert.deepEqual(summary.reads, { identity: 1, active: 1, "map:3:3:7": 2 });
    await client.sendMsg({devicePath, msg: mapRequest});
    const updatedPage = "01".repeat(64);
    bridge.replace({...snapshot, pages: {...pages, "map:3:3:7": updatedPage}}, 1);
    assert.equal((await read()).response.msg[0], 0, "in-flight response crossed revisions");
    await client.sendMsg({devicePath, msg: mapRequest});
    assert.equal((await read()).response.msg[0], 1, "desktop did not read replacement data");
    assert.equal(summary.revision, 1);
    assert.throws(() => bridge.replace({ ...snapshot, source: "synthetic" }, 2), /Origem/);
    assert.throws(() => bridge.replace({ ...snapshot, pages: {} }, 2), /incompleto/);
    assert((await client.setLightType({devicePath})).response.err);

    const root = fs.mkdtempSync(path.join(os.tmpdir(), "x98-refresh-"));
    try {
        const copy = path.join(root, "x98-read-only-physical");
        const app = path.join(copy, "resources", "app");
        const js = path.join(app, "dist", "js");
        fs.mkdirSync(js, { recursive: true });
        fs.writeFileSync(path.join(js, "x98-read-only-snapshot.mjs"), "export default null");
        const input = path.join(root, "capture.json");
        const published = path.join(app, "x98-read-only-update.json");
        const run = () => spawnSync(process.execPath,
            [path.join(__dirname, "../tools/read-only/publish.mjs"), copy, input], { encoding: "utf8" });

        fs.writeFileSync(input, JSON.stringify(snapshot));
        assert.equal(run().status, 0);
        assert.equal(JSON.parse(fs.readFileSync(published, "utf8")).revision, 1);
        assert.equal(run().status, 0);
        const previous = fs.readFileSync(published, "utf8");
        assert.equal(JSON.parse(previous).revision, 2);
        fs.writeFileSync(input, JSON.stringify({ ...snapshot, pages: {} }));
        assert.notEqual(run().status, 0);
        assert.equal(fs.readFileSync(published, "utf8"), previous);
        assert.deepEqual(fs.readdirSync(app).sort(), ["dist", "x98-read-only-update.json"]);
    } finally {
        fs.rmSync(root, { recursive: true });
    }
    console.log("PASS snapshot protegido, validação de parâmetros e comprimento, gravações recusadas e respostas isoladas.");
})().catch(error => { console.error(error); process.exitCode = 1; });
