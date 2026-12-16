"use strict";
const assert = require("node:assert/strict");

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
    const client = createReadOnlyClient(snapshot, event => { summary = event; });
    const devicePath = (await new Promise(resolve => client.watchDevList().responses.onMessage(resolve)))
        .devList[0].oneofDev.dev.path;
    assert.equal(summary.announced, true);

    const send = (...bytes) => client.sendMsg({devicePath, msg: Uint8Array.from(bytes)});
    const read = () => client.readMsg({devicePath});
    for (let command = 0; command < 256; command++) {
        if (command === 143) continue;
        assert((await send(command)).response.err, "unknown opcode was permitted");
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
    console.log("PASS snapshot protegido, validação de parâmetros e comprimento, gravações recusadas e respostas isoladas.");
})().catch(error => { console.error(error); process.exitCode = 1; });
