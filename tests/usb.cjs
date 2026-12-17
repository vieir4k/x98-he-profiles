const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { spawnSync } = require("node:child_process");

const patch = fs.readFileSync(path.join(__dirname,"..","Instalar-Perfis.ps1"),"utf8");
const source = patch.slice(patch.indexOf("const x98LightingRequests="),patch.indexOf("function requestX98Lighting("));
const rateSetting = patch.slice(patch.indexOf("function X98RateSetting("),patch.indexOf("function X98Picker("));
assert.ok(source);

function verifyHubBufferParser() {
    if(process.platform!=="win32")return;
    const probe=patch.match(/\$x98UsbIntervalProbe = @'\r?\n([\s\S]*?)\r?\n'@/)[1];
    const native=probe.match(/\$native = @"\r?\n([\s\S]*?)\r?\n"@/)[1];
    const assertions=String.raw`
$ErrorActionPreference = 'Stop'
foreach ($layout in @(@(27,11),@(28,12))) {
    $countOffset,$stride = $layout
    $first = $countOffset + 8
    $size = $first + (3 * $stride)
    $packet = New-Object byte[] $size
    $packet[0]=2; $packet[4]=18; $packet[5]=1; $packet[7]=2
    $packet[12]=0x51; $packet[13]=0x31; $packet[14]=0x29; $packet[15]=0x50
    $packet[22]=1; $packet[23]=2; $packet[$countOffset]=3; $packet[$countOffset+4]=1
    for ($i=0; $i -lt 3; $i++) {
        $offset = $first + ($i*$stride)
        $packet[$offset]=7; $packet[$offset+1]=5; $packet[$offset+2]=0x81+$i
        $packet[$offset+3]=3; $packet[$offset+6]=$i+1
    }
    $packet[$first+$stride+2]=2
    $intervals = [X98HubInterval]::Parse($packet,$size,2)
    if (($intervals -join ',') -ne '1,3') { throw 'Invalid interrupt IN intervals' }
    if ([X98HubInterval]::Parse($packet,$size,1).Length) { throw 'Wrong port accepted' }
    if ([X98HubInterval]::Parse($packet,$first,2).Length) { throw 'Truncated layout accepted' }
    $packet[14]=0x28
    if ([X98HubInterval]::Parse($packet,$size,2).Length) { throw 'Wrong product accepted' }
    $packet[14]=0x29; $packet[$first+6]=17
    if ([X98HubInterval]::Parse($packet,$size,2).Length) { throw 'Invalid bInterval accepted' }
    $packet[$first+6]=1; $packet[23]=1
    if ([X98HubInterval]::Parse($packet,$size,2).Length) { throw 'Unverified bus speed accepted' }
}`;
    const script="$ErrorActionPreference = 'Stop'\nAdd-Type -TypeDefinition @'\n"+native+"\n'@\n"+assertions;
    const shell=path.join(process.env.SystemRoot,"System32","WindowsPowerShell","v1.0","powershell.exe");
    const result=spawnSync(shell,["-NoProfile","-NonInteractive","-EncodedCommand",Buffer.from(script,"utf16le").toString("base64")],
        {encoding:"utf8",windowsHide:true,timeout:10000});
    assert.equal(result.status,0,result.error?.message||result.stderr);
}
const device = {
    isOnline:true, deviceType:{id:2964,connect:"usb"},
    KB改键设置:{当前按键层:0},
    读取设备状态事件:"none_调用结束", 恢复默认状态事件:"none_调用结束",
    其他设置:{reportRate:1000}
};
let factory=null;
const messages=[];
let intervalResponse;
let intervalCalls=0;
const api = Function("localStorage","v","Zi","xs","xe","window","d","h","R","X98Picker",
    source+rateSetting+";return {requestX98Snapshot,processX98Snapshot,requestX98Restore,processX98Restore,readX98ReportRate,readX98ConfiguredRate,requestX98RateChange,applyX98RequestedRate,readX98UsbIntervals,formatX98UsbIntervals,X98RateSetting};")(
    {getItem:()=>JSON.stringify(factory)}, {getCurrentDevice:()=>device,languageCode:"pt"},
    {matrixToConfigs:(original,matrix)=>matrix[2]===original[2]?[]:[{type:"forbidden",original:4,index:0}]},
    {Bit7:0}, {error:message=>messages.push(message)}, {require:module=>{
        if(module==="process")return {platform:"win32",env:{SystemRoot:"C:\\Windows"}};
        if(module==="path")return path.win32;
        assert.equal(module,"child_process");
        return {execFile(exe,args,options,done){
            intervalCalls++;
            assert.equal(exe,"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe");
            assert.deepEqual(args.slice(0,3),["-NoProfile","-NonInteractive","-EncodedCommand"]);
            assert.equal(options.windowsHide,true);
            queueMicrotask(()=>done(null,intervalResponse));
        }};
    }}, {jsx:(type,props)=>({type,props}),jsxs:(type,props)=>({type,props})},
    {useState:()=>[{device,intervals:[125]}],useEffect:()=>{},Fragment:"fragment"}, "row","picker"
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
function rateReply(code=0){
    const response=new Uint8Array(64);
    response.set([0x83,0,code,0,0,0,0,0x7c]);
    return response;
}
let replyToRate=async()=>rateReply(3);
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
        FEA_CMD_GET_REPORT:0x83,
        commonMsg:async (packet, checksum)=>{
            if (packet[0] === 0x83) {
                assert.deepEqual(Array.from(packet),[0x83,0,0,0,0,0,0,0]);
                assert.equal(checksum,0);
                return replyToRate();
            }
            return missingPacket&&packet[1]===3?undefined:new Uint8Array(64);
        },
        getCurrentProfile:async()=>physicalSlot,
        async getKeyConfig(_,layer){await readPackets(this,17,8);return configs(layer)},
        async getMultiMagnetismInfo(){await readPackets(this,18,14);return magnetic},
        getReportRate:async()=>assert.fail("Never use the OEM decoder for the X98 HE USB rate"),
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
    verifyHubBufferParser();
    assert.equal(api.readX98ConfiguredRate(device),undefined,"a cached setting is not proof");
    const settings=api.X98RateSetting({device,title:"Taxa configurada",current:undefined,options:[1000,8000]});
    assert.equal(settings.props.children[0].props.children.props.placeholder,"Não confirmada");
    assert.equal(settings.props.children[1].props.children.join(""),"Intervalo USB · 125 µs (8.000 intervalos/s)");
    intervalResponse="[1,1,1]";
    assert.deepEqual(await Promise.all([api.readX98UsbIntervals(device),api.readX98UsbIntervals(device)]),[[125],[125]]);
    assert.equal(intervalCalls,1);
    intervalResponse="[3,1]";
    assert.deepEqual(await api.readX98UsbIntervals(device),[125,500]);
    for (const invalid of ["[0]","[17]","[\"1\"]","{}","garbled"]) {
        intervalResponse=invalid;
        assert.deepEqual(await api.readX98UsbIntervals(device),[]);
    }

    const echo=rateReply();
    const omitted=rateReply();
    omitted[7]=0;
    const marked=rateReply();
    marked[63]=0xa6;
    const unrelated=rateReply(3);
    unrelated[0]=0x84;
    for(const malformed of [echo,omitted,marked,echo.slice(0,8),unrelated,rateReply(7),undefined]){
        replyToRate=async()=>malformed;
        assert.equal(await api.readX98ReportRate(driver.dev),undefined);
    }
    for(const [i,rate] of [4000,2000,1000,500,250,125].entries()){
        replyToRate=async()=>rateReply(i+1);
        assert.equal(await api.readX98ReportRate(driver.dev),rate);
    }
    replyToRate=async()=>rateReply(3);

    const stages = [];
    const request = api.requestX98Snapshot(device,0,(phase,outcome)=>stages.push([phase,outcome]));
    await assert.rejects(api.requestX98Snapshot(device,0),/andamento/);
    await api.processX98Snapshot(driver);
    const captured = await request;
    assert.deepEqual(captured.configValuesForAllSonProfiles.map(layer=>layer[0].value),[0,1,2,3]);
    assert.equal(captured.reportRate,1000);
    assert.equal(api.readX98ConfiguredRate(device),1000);
    assert.deepEqual(calls,[]);
    assert.deepEqual(stages,[["identify","ok"],["mapping","ok"],["magnetic","ok"]]);

    replyToRate=async()=>echo;
    const withoutRate=api.requestX98Snapshot(device,0);
    await api.processX98Snapshot(driver);
    assert.deepEqual(await withoutRate,{...captured,reportRate:undefined});
    assert.equal(api.readX98ConfiguredRate(device),undefined);
    await api.applyX98RequestedRate(driver);
    const refusedRate=assert.rejects(api.requestX98Restore(device,0,{...captured,reportRate:8000}),
        error=>!error.outcomeUnknown&&/não confirmou a taxa/.test(error.message));
    await api.processX98Restore(driver);
    await refusedRate;
    assert.deepEqual(writes,[],"an unconfirmed restore must stop before writing mappings");

    replyToRate=async()=>{physicalSlot=1;throw Error("USB indisponível");};
    const changedDuringOptionalRead=assert.rejects(api.requestX98Snapshot(device,0),/slot mudou/);
    await api.processX98Snapshot(driver);
    await changedDuringOptionalRead;
    physicalSlot=0;
    replyToRate=async()=>rateReply(3);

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
    const requested=[];
    const setReportRate=driver.dev.setReportRate;
    driver.dev.setReportRate=async rate=>{requested.push(rate);return true};
    api.requestX98RateChange(device,999);
    await api.applyX98RequestedRate(driver);
    assert.deepEqual(requested,[]);
    api.requestX98RateChange(device,8000);
    replyToRate=async()=>echo;
    await api.applyX98RequestedRate(driver);
    await api.applyX98RequestedRate(driver);
    assert.deepEqual(requested,[8000],"a selection is sent once without a background retry");
    assert.equal(api.readX98ConfiguredRate(device),undefined);
    assert.match(messages.at(-1),/não confirmou/);
    api.requestX98RateChange(device,500);
    replyToRate=async()=>rateReply(4);
    await api.applyX98RequestedRate(driver);
    assert.equal(api.readX98ConfiguredRate(device),500);
    assert.deepEqual(requested,[8000,500]);
    driver.dev.setReportRate=setReportRate;
    replyToRate=async()=>rateReply(3);

    physicalSlot=device.KB改键设置.当前按键层=2;
    const refusedCount=writes.length;
    const refused=assert.rejects(api.requestX98Restore(device,2,null,undefined,()=>{
        throw new Error("Armazenamento indisponível");
    }),error=>error.outcomeUnknown===false&&/Armazenamento/.test(error.message));
    await api.processX98Restore(driver);
    await refused;
    assert.equal(writes.length,refusedCount);
    let plan;
    const writesBeforeReset=writes.length;
    const reset=api.requestX98Restore(device,2,null,undefined,expected=>{
        assert.equal(writes.length,writesBeforeReset,"the receipt must be persisted before the first write");
        assert.equal(expected.layers.length,4);
        assert.equal(expected.magnetismModes[0].travel,2);
        assert.equal(expected.magnetismModes[0].fire,false);
        plan=expected;
    });
    await api.processX98Restore(driver);
    await reset;
    assert.ok(plan);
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
