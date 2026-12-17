const fs=require("node:fs");
const path=require("node:path");
const assert=require("node:assert/strict");
const source=fs.readFileSync(path.join(__dirname,"../perfis.mjs"),"utf8");
function section(start,end){
    const a=source.indexOf(start), b=source.indexOf(end,a+1);
    assert(a>=0&&b>a,start);
    return source.slice(a,b);
}

function storage(initial){
    const values=new Map(Object.entries(initial));
    return {
        getItem:key=>values.get(key)??null,
        setItem(key,value){ if(this.fail?.(key,value))throw new Error("QuotaExceededError");values.set(key,value); },
        removeItem:key=>values.delete(key),
        read:()=>Object.fromEntries(values)
    };
}
const api=Function("crypto", section("const deviceId","const keyboard")+section("const receiptKey","function recordUsb")+
    section("function object","function profileName")+section("function canonical","function addToCatalog")+
    section("const keyIdentity","function changesIn")+
    section("function backupRecoveryData","let migration;")+
    "return {backupRecoveryData,undoBackupTransaction,commitBackupTransaction,readWriteReceipt,confirmWriteReceipt,withWriteReceipt,receiptKey,slotsKey,catalogKey,artKey,recoveryKey,backupJournalKey}")(require("node:crypto").webcrypto);

async function test(){
    const {backupRecoveryData,undoBackupTransaction,commitBackupTransaction,withWriteReceipt,readWriteReceipt,confirmWriteReceipt,
        receiptKey,slotsKey,catalogKey,artKey,recoveryKey,backupJournalKey}=api;
    const original={[slotsKey]:'["Perfil original"]',[catalogKey]:'[]',[artKey]:'{"colors":[]}',other:"preservar"};
    const changes=[[catalogKey,["Arquivado"]],[slotsKey,["Preparado"]],[artKey,{colors:["#ffd634"]}]];
    for (const raw of ["{truncado",JSON.stringify({version:1,before:[[slotsKey,"[]"],[slotsKey,"[]"]]})]) {
        const saved = {...original,[backupJournalKey]:raw,[recoveryKey]:"histórico"};
        const corrupted = storage(saved);
        assert.throws(()=>undoBackupTransaction(corrupted),/registro de recuperação do backup está inválido/);
        assert.throws(()=>commitBackupTransaction(changes,corrupted),/registro de recuperação do backup está inválido/);
        assert.deepEqual(corrupted.read(),saved,"damage must be preserved until exported or repaired");
        const {format,records}=backupRecoveryData(corrupted);
        assert.equal(format,"x98he-local-recovery-v1");
        assert.deepEqual(records,{[backupJournalKey]:raw,[slotsKey]:saved[slotsKey],[catalogKey]:saved[catalogKey],
            [artKey]:saved[artKey],[recoveryKey]:"histórico"});
    }
    for(const key of [backupJournalKey,catalogKey,slotsKey,artKey]){
        const disk=storage(original);
        disk.fail=(k,v)=>k===key && v!==original[key];
        assert.throws(()=>commitBackupTransaction(changes,disk),/revertida|Quota/);
        assert.deepEqual(disk.read(),original,key);
    }
    const disk=storage(original);
    const before=changes.map(([key])=>[key,disk.getItem(key)]);
    disk.setItem(backupJournalKey,JSON.stringify({version:1,before}));
    disk.setItem(catalogKey,'["Parcial"]');
    disk.removeItem(slotsKey);
    disk.fail=(key)=>key===artKey;
    assert.throws(()=>undoBackupTransaction(disk),/Quota/);
    assert(disk.getItem(backupJournalKey));
    disk.fail=null;
    assert.equal(undoBackupTransaction(disk),true);
    assert.deepEqual(disk.read(),original);
    assert.equal(commitBackupTransaction(changes,disk),true);
    const committed=disk.read();
    assert.equal(commitBackupTransaction(changes,disk),false);
    assert.deepEqual(disk.read(),committed);

    const fail=new Error("USB desconectado");
    const expected={
        value:[{original:4,index:0,type:"combo",key:5}],
        configValuesForAllSonProfiles:[[],[],[{original:7,index:0,type:"ConfigMacro",macroIndex:3,repeatCount:1,
            macro:[{type:"keyboard",action:"down",value:4}]}],[]],
        magnetismModes:[{original:4,index:0,option:"normal",travel:2,fire:true,firePressTravel:.005},
            {original:7,index:0,option:"snap",bindKeyOriginal:8,bindKeyIndex:0}],
        lighting:{type:"LightUserPicture",option:0,bright:4,speed:1,rgb:0,dazzle:false,
            picture:[{hid:4,index:0,rgb:123},{hid:7,index:0,rgb:456}]},
        reportRate:1000
    };
    const write=fn=>withWriteReceipt(1,"profile",fn,disk);
    await assert.rejects(write(async step=>{step("identify","failed",1);throw Object.assign(new Error("Outro slot"),{outcomeUnknown:false})}),/Outro slot/);
    assert.equal(readWriteReceipt(1,disk).result,"failed");
    await assert.rejects(write(async (step,expect)=>{
        await expect(expected);
        assert.equal(Object.keys(readWriteReceipt(1,disk).expected).length,4);
        step("mapping","ok",10);
        step("magnetic","unknown",15);
        throw fail;
    }),/desconectado/);
    const receipt=readWriteReceipt(1,disk);
    assert.equal(receipt.result,"partial");
    assert.deepEqual(receipt.steps.map(x=>x.phase),["mapping","magnetic"]);
    const reopened=storage(disk.read());
    const blocked = () => withWriteReceipt(1,"profile",()=>assert.fail("escrita durante revisão"),reopened);
    await assert.rejects(blocked(),/Conferir por USB/);
    assert.equal(await confirmWriteReceipt(0,expected,reopened),"none");
    for(const reading of [{},{...expected,lighting:undefined},{...expected,reportRate:undefined},
        {...expected,magnetismModes:[]},{...expected,configValuesForAllSonProfiles:[[],[],[]]}]){
        assert.equal(await confirmWriteReceipt(1,reading,reopened),"incomplete");
    }
    for(const alter of [
        p=>p.value[0].key=6,
        p=>p.configValuesForAllSonProfiles[2][0].macro[0].value=8,
        p=>p.magnetismModes[0].firePressTravel=.01,
        p=>p.magnetismModes[1].bindKeyOriginal=9,
        p=>p.lighting.bright=3,
        p=>p.lighting.picture[0].rgb=999,
        p=>p.reportRate=2000,
    ]){
        const reading=structuredClone(expected);
        alter(reading);
        assert.equal(await confirmWriteReceipt(1,reading,reopened),"mismatch");
        assert.deepEqual(readWriteReceipt(1,reopened),receipt);
        await assert.rejects(blocked(),/Conferir por USB/);
    }
    const reordered=structuredClone(expected);
    reordered.magnetismModes.reverse();
    reordered.lighting.picture.reverse();
    assert.equal(await confirmWriteReceipt(1,reordered,reopened),"match");
    assert.equal(readWriteReceipt(1,reopened).result,"reconciled");
    assert.equal(await confirmWriteReceipt(1,expected,disk),"match");
    await assert.rejects(write(async (step,expect,verify)=>{
        await expect(expected);step("mapping","ok",1);await verify(expected);throw Error("Quota na cópia");
    }),/Quota/);
    assert.equal(readWriteReceipt(1,disk).result,"localFailed");
    await assert.rejects(write(async (step,expect,verify)=>{
        await expect(expected);step("mapping","accepted",1);await verify({...expected,reportRate:2000});
    }),/leitura final/);
    assert.equal(readWriteReceipt(1,disk).result,"partial");
    await assert.rejects(write(()=>assert.fail()),/Conferir/);
    assert.equal(await confirmWriteReceipt(1,expected,disk),"match");
    await write(async (step,expect,verify)=>{
        await expect({...expected,lighting:{type:"LightOff",bright:2}});step("rgb","ok",1);
        await verify({...expected,lighting:{type:"LightOff",bright:1}});
    });
    assert.equal(readWriteReceipt(1,disk).result,"confirmed");

    const restart=storage({});
    restart.fail=(key,value)=>key===receiptKey(1) && JSON.parse(value).result!=="pending";
    await assert.rejects(withWriteReceipt(1,"rgb",async(_,expect)=>{await expect(expected);throw fail;},restart));
    const afterCrash=storage(restart.read());
    assert.equal(readWriteReceipt(1,afterCrash).result,"pending");
    await assert.rejects(withWriteReceipt(1,"rgb",()=>assert.fail(),afterCrash),/Conferir/);
    afterCrash.fail=()=>true;
    await assert.rejects(confirmWriteReceipt(1,expected,afterCrash),/Quota/);
    assert.equal(readWriteReceipt(1,afterCrash).result,"pending");
    afterCrash.fail=null;
    const checking=confirmWriteReceipt(1,expected,afterCrash);
    afterCrash.setItem(receiptKey(1),JSON.stringify({...receipt,id:"newer"}));
    await assert.rejects(checking,/comprovante mudou/);
    assert.equal(readWriteReceipt(1,afterCrash).id,"newer");
    for(const old of [JSON.stringify({version:1,slot:1,result:"partial",steps:[]}),"{",JSON.stringify({...receipt,expected:undefined})]){
        const legacy=storage({[receiptKey(1)]:old});
        assert.equal(await confirmWriteReceipt(1,expected,legacy),"no-reference");
        assert.equal(legacy.getItem(receiptKey(1)),old);
        await assert.rejects(withWriteReceipt(1,"rgb",()=>assert.fail(),legacy),/Conferir/);
    }
    const noDisk=storage({});
    noDisk.fail=()=>true;
    await assert.rejects(withWriteReceipt(1,"rgb",()=>assert.fail(),noDisk),/não começou/);
    const noReferenceStorage=storage({});
    noReferenceStorage.fail=(_,value)=>!!JSON.parse(value).expected;
    await assert.rejects(withWriteReceipt(1,"rgb",async(_,expect)=>{
        await expect(expected);assert.fail("gravou sem persistir a referência");
    },noReferenceStorage),/valores esperados/);
    assert.equal(readWriteReceipt(1,noReferenceStorage).result,"failed");
    console.log("PASS backup journal, receipt restart, exact readback, incomplete and legacy receipts, and storage failures");
}
test().catch(error=>{console.error(error);process.exitCode=1});
