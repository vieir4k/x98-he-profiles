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
let factory=null;
const api = Function("localStorage","v","Zi",source+";return {requestX98Snapshot,processX98Snapshot,requestX98Restore,processX98Restore};")(
    {getItem:()=>JSON.stringify(factory)}, {getCurrentDevice:()=>device},
    {matrixToConfigs:(original,matrix)=>matrix[2]===original[2]?[]:[{type:"forbidden",original:4,index:0}]}
);
const calls = [];
let physicalSlot = 0;
let failingLayer = -1;
let missingPacket = false;
async function readPackets(dev,command,count) {
    for(let i=0;i<count;i++)await dev.commonMsg([command,i]);
}
const configs = layer => layer === failingLayer ? undefined : [{original:4,index:0,value:layer}];
let magnetic = [{original:4,index:0,travel:1.4}];
const writes = [];
const driver = {
    dj:device,
    maxMacro:16,
    ___getOtherCpMacroIDList:()=>[],
    ___存储按键信息:()=>{},
    ___获取所有按键信息:async()=>{},
    dev:{
        deviceType:device.deviceType,
        defaultMatrix:[0,0,4,0],
        FEA_CMD_GET_KEYMATRIX:17,
        FEA_CMD_GET_MULTI_MAGNETISM:18,
        commonMsg:async packet=>missingPacket&&packet[1]===3?undefined:new Uint8Array(64),
        getCurrentProfile:async()=>physicalSlot,
        async getKeyConfig(_,layer){await readPackets(this,17,8);return configs(layer)},
        async getMultiMagnetismInfo(){await readPackets(this,18,14);return magnetic},
        getReportRate:async()=>1000,
        setKeyConfig:async(configs,index,layer)=>{calls.push(layer);writes.push({configs,index,layer});return true},
        _configsToMatrix:async()=>[1],
        async _getKeyMatrix(_,layer){await readPackets(this,17,8);return layer===failingLayer?[0]:[1]},
        setMultiMagnetismInfo:async modes=>{
            magnetic=modes;
            return true;
        },
        setReportRate:async()=>assert.fail("Reset must preserve the polling rate"),
        reset:async()=>assert.fail("Reset must not invoke the global firmware reset")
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

    physicalSlot=device.KB改键设置.当前按键层=2;
    const reset=api.requestX98Restore(device,2,null);
    await api.processX98Restore(driver);
    await reset;
    assert.deepEqual(writes.slice(-4).map(({index,layer})=>[index,layer]),[[2,0],[2,1],[2,2],[2,3]]);
    assert.deepEqual(writes.at(-4).configs,[]);
    assert.equal(writes.at(-3).configs[0].type,"forbidden");
    assert.equal(magnetic[0].travel,2);
    assert.equal(magnetic[0].fire,false);
    // The two last padding values change between X98 reads, including after a successful reset.
    const table=Array.from({length:128},(_,i)=>({original:i<102?4+i:0,index:i<102?0:i-102,
        travel:1,liftTravel:1,option:"normal",fire:true,topDeadZoneTravel:i===127?.01:0}));
    driver.dev.defaultMatrix=table.flatMap(key=>[0,0,key.original,0]);
    magnetic=structuredClone(table);
    let drift=false;
    driver.dev.setMultiMagnetismInfo=async values=>{
        magnetic=structuredClone(values);
        assert.equal(magnetic.length,128);
        assert.equal(magnetic[125].travel,1);
        magnetic[126].topDeadZoneTravel=.84;
        magnetic[127].topDeadZoneTravel=.01;
        if(drift)magnetic[0].topDeadZoneTravel=0;
        return true;
    };
    async function resetCurrent(){
        const result=api.requestX98Restore(device,2,null);
        await api.processX98Restore(driver);
        return result;
    }
    await resetCurrent();
    assert(magnetic.slice(0,102).every(key=>key.travel===2&&key.liftTravel===2.8&&!key.fire&&key.topDeadZoneTravel===.3));
    const snapshot=api.requestX98Snapshot(device,2);
    await api.processX98Snapshot(driver);
    assert.equal((await snapshot).magnetismModes.length,102);
    drift=true;
    await assert.rejects(resetCurrent(),err=>err.outcomeUnknown&&/Tecla A .*zona morta superior/.test(err.message));
    drift=false;
    device.deviceType.version={usb:1300};
    factory={firmware:1300,magnetic:magnetic.slice(0,102).map(key=>({...key,liftTravel:2,deadZoneTravel:.15}))};
    await resetCurrent();
    assert.equal(magnetic[20].deadZoneTravel,.15);
    device.deviceType.version.usb++;
    await resetCurrent();
    assert.equal(magnetic[20].deadZoneTravel,.3);
    magnetic.splice(1,1);
    const count=writes.length;
    await assert.rejects(resetCurrent(),/teclas físicas/);
    assert.equal(writes.length,count);
    magnetic=structuredClone(table);
    let reads=0;
    driver.dev.getCurrentProfile=async()=>++reads<=2?2:0;
    await assert.rejects(resetCurrent(),/slot mudou/);
    assert.equal(writes.length,count+1);
    assert.equal(writes.at(-1).index,2);
    console.log("PASS physical keys, reserved bytes, real mismatch, firmware defaults and mid-write slot change");
    console.log("PASS read-only snapshot, failed read, slot mismatch, write verification, retry, and per-slot reset");
}

run().catch(error=>{console.error(error);process.exitCode=1});
