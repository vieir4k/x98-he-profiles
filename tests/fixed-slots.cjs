const fs = require("node:fs");
const assert = require("node:assert/strict");
const path = require("node:path");
const panel = fs.readFileSync(path.join(__dirname, "..", "perfis.mjs"), "utf8");
const source = panel.slice(panel.indexOf("const deviceId"), panel.indexOf("function download("));
const key = "attackshark-x98he-profiles-v3";
const empty = {name:"Perfil 2",profile:null,clearedAt:123};
const profile = {deviceType:{id:2964},name:"Work",value:[{original:4,type:"ConfigNormal",value:6}]};
const slots = [{name:"FPS",profile:{...profile,name:"FPS"}}, empty, {name:"Work",profile}, {name:"",profile:null}];
const state = new Map([[key, JSON.stringify(slots)]]);
const api = Function("localStorage", source + ";return {readSlots,removeSlotBackup,addToCatalog,readCatalog}")({
    getItem:k=>state.get(k)??null,
    setItem(){throw Error("Reading existing slots must not change their positions.");}
});
(async () => {
    const current = await api.readSlots();
    assert.equal(current.length,4);
    assert.equal(current[2].profile.name,"Work");
    assert.equal(current[2].needsRestore,false);
    const next = api.removeSlotBackup(current,0);
    assert.equal(next[0].profile,null);
    assert.equal(next[0].name,"FPS");
    assert.deepEqual(next.slice(1), current.slice(1));
    const archived = api.addToCatalog([], [profile], 2);
    state.set("attackshark-x98he-library-v1",JSON.stringify(archived));
    assert.equal(api.readCatalog()[0].slot,2);
    assert.equal(api.readCatalog()[0].profile.name,"Work");
    console.log("PASS fixed slot order, legacy empty positions and archive provenance");
})().catch(error=>{console.error(error);process.exitCode=1});
