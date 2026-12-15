const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const patch = fs.readFileSync(path.join(__dirname,"..","Instalar-Perfis.ps1"),"utf8");
const source = patch.slice(patch.indexOf("const x98LightingRequests="),patch.indexOf("function requestX98Lighting("));
assert.ok(source);
const device = {
    isOnline:true, deviceType:{id:2964,connect:"usb"},
    KB改键设置:{当前按键层:0},
    读取设备状态事件:"none_调用结束", 恢复默认状态事件:"none_调用结束",
    其他设置:{reportRate:1000}
};
const api = Function("v",source+";return {requestX98Snapshot,processX98Snapshot,requestX98Restore,processX98Restore};")(
    {getCurrentDevice:()=>device}
);
const calls = [];
let physicalSlot = 0;
let failingLayer = -1;
let missingPacket = false;
async function readPackets(dev,command,count) {
    for(let i=0;i<count;i++)await dev.commonMsg([command,i]);
}
const configs = layer => layer === failingLayer ? undefined : [{original:4,index:0,value:layer}];
const magnetic = [{original:4,index:0,travel:1.4}];
const driver = {
    dj:device,
    maxMacro:16,
    ___getOtherCpMacroIDList:()=>[],
    ___存储按键信息:()=>{},
    ___获取所有按键信息:async()=>{},
    dev:{
        FEA_CMD_GET_KEYMATRIX:17,
        FEA_CMD_GET_MULTI_MAGNETISM:18,
        commonMsg:async packet=>missingPacket&&packet[1]===3?undefined:new Uint8Array(64),
        getCurrentProfile:async()=>physicalSlot,
        async getKeyConfig(_,layer){await readPackets(this,17,8);return configs(layer)},
        async getMultiMagnetismInfo(){await readPackets(this,18,14);return magnetic},
        getReportRate:async()=>1000,
        setKeyConfig:async(_,__,layer)=>{calls.push(layer);return true},
        _configsToMatrix:async()=>[1],
        async _getKeyMatrix(_,layer){await readPackets(this,17,8);return layer===failingLayer?[0]:[1]},
        setMultiMagnetismInfo:async()=>true
    }
};

async function run() {
    const stages = [];
    const request = api.requestX98Snapshot(device,0,(phase,outcome)=>stages.push([phase,outcome]));
    await assert.rejects(api.requestX98Snapshot(device,0),/andamento/);
    await api.processX98Snapshot(driver);
    const captured = await request;
    assert.deepEqual(captured.configValuesForAllSonProfiles.map(layer=>layer[0].value),[0,1,2,3]);
    assert.equal(captured.reportRate,1000);
    assert.deepEqual(calls,[]);
    assert.deepEqual(stages,[["identify","ok"],["mapping","ok"],["magnetic","ok"]]);

    missingPacket=true;
    const truncated=assert.rejects(api.requestX98Snapshot(device,0),/pacotes USB/);
    await api.processX98Snapshot(driver);
    await truncated;
    missingPacket=false;

    failingLayer = 2;
    const missing = assert.rejects(api.requestX98Snapshot(device,0),/camada 3/);
    await api.processX98Snapshot(driver);
    await missing;
    physicalSlot = 1;
    const wrong = assert.rejects(api.requestX98Snapshot(device,0),/slot ativo/);
    await api.processX98Snapshot(driver);
    await wrong;
    assert.deepEqual(calls,[]);

    physicalSlot = 0;
    const partial = assert.rejects(api.requestX98Restore(device,0,captured,(phase,outcome)=>stages.push([phase,outcome])),
        error=>error.outcomeUnknown === true && /camada 3/.test(error.message));
    await api.processX98Restore(driver);
    await partial;
    assert.deepEqual(calls,[0,1,2,3]);
    assert.deepEqual(stages.at(-1),["mapping","unknown"]);

    failingLayer = -1;
    const retry = api.requestX98Restore(device,0,captured);
    await api.processX98Restore(driver);
    await retry;
    assert.deepEqual(calls,[0,1,2,3,0,1,2,3]);
    console.log("PASS read-only snapshot, failed read, slot mismatch, write verification and retry");
}

run().catch(error=>{console.error(error);process.exitCode=1});
