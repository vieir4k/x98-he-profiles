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
const api=Function(section("const deviceId","const keyboard")+section("const receiptKey","function recordUsb")+
    section("function undoBackupTransaction","let migration;")+
    "return {undoBackupTransaction,commitBackupTransaction,readWriteReceipt,confirmWriteReceipt,withWriteReceipt,receiptKey,slotsKey,catalogKey,artKey,backupJournalKey}")();

async function test(){
    const {undoBackupTransaction,commitBackupTransaction,withWriteReceipt,readWriteReceipt,confirmWriteReceipt,
        receiptKey,slotsKey,catalogKey,artKey,backupJournalKey}=api;
    const original={[slotsKey]:'["Perfil original"]',[catalogKey]:'[]',[artKey]:'{"colors":[]}',other:"preservar"};
    const changes=[[catalogKey,["Arquivado"]],[slotsKey,["Preparado"]],[artKey,{colors:["#ffd634"]}]];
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
    const write=(fn,coverage={})=>withWriteReceipt(1,"profile",coverage,fn,disk);
    await assert.rejects(write(async step=>{step("identify","failed",1);throw Object.assign(new Error("Outro slot"),{outcomeUnknown:false})}),/Outro slot/);
    assert.equal(readWriteReceipt(1,disk).result,"failed");
    await assert.rejects(write(async step=>{
        step("mapping","ok",10);
        step("magnetic","unknown",15);
        throw fail;
    },{rgb:true,rate:true}),/desconectado/);
    const receipt=readWriteReceipt(1,disk);
    assert.equal(receipt.result,"partial");
    assert.deepEqual(receipt.steps.map(x=>x.phase),["mapping","magnetic"]);
    await assert.rejects(write(()=>assert.fail("escrita durante revisão")),/Conferir por USB/);
    assert.equal(confirmWriteReceipt(1,{},disk),false);
    assert.equal(confirmWriteReceipt(1,{lighting:{type:"LightOff"}},disk),false);
    assert.equal(confirmWriteReceipt(1,{lighting:{type:"LightOff"},reportRate:1000},disk),true);
    await assert.rejects(write(async (step,confirmed)=>{step("mapping","ok",1);confirmed();throw Error("Quota na cópia")}),/Quota/);
    assert.equal(readWriteReceipt(1,disk).result,"localFailed");
    await write(async (step,confirmed)=>{step("mapping","accepted",1);confirmed();step("local","ok",2)});
    assert.equal(readWriteReceipt(1,disk).result,"accepted");
    assert.equal(readWriteReceipt(1,disk).steps[0].result,"accepted");
    await assert.rejects(write(()=>assert.fail()),/Conferir/);
    assert.equal(confirmWriteReceipt(1,{},disk),true);
    await write(async (step,confirmed)=>{step("mapping","ok",1);confirmed();});
    assert.equal(readWriteReceipt(1,disk).result,"confirmed");

    const restart=storage({});
    restart.fail=(key,value)=>key===receiptKey(1) && JSON.parse(value).result!=="pending";
    await assert.rejects(withWriteReceipt(1,"rgb",{rgb:true},async()=>{throw fail},restart));
    assert.equal(readWriteReceipt(1,storage(restart.read())).result,"pending");
    await assert.rejects(withWriteReceipt(1,"rgb",{},()=>assert.fail(),storage(restart.read())),/Conferir/);
    const noDisk=storage({});
    noDisk.fail=()=>true;
    await assert.rejects(withWriteReceipt(1,"rgb",{},()=>assert.fail(),noDisk),/não começou/);
    console.log("PASS journal, quota at each write, repeated recovery, pending receipts across restart, partial USB and read-only reconciliation");
}
test().catch(error=>{console.error(error);process.exitCode=1});
