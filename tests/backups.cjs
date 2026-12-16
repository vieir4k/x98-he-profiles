const fs = require("node:fs");
const path = require("node:path");
const assert = require("node:assert/strict");
const panel = fs.readFileSync(path.join(__dirname, "..", "perfis.mjs"), "utf8");
function section(start,end){
    const a=panel.indexOf(start), b=panel.indexOf(end,a+1);
    assert(a>=0&&b>a);
    return panel.slice(a,b);
}
const source=section("const deviceId","function writeSlots(")+
    section("    function commitLocalChanges(", "    function saveCatalog(")+
    section("    const kitFormat =", "    const utility =")+
    section("    async function digest(", '    find("[data-kit]").onclick');
const sample={deviceType:{id:2964},name:"Work",value:[{original:4,type:"ConfigNormal",value:6}]};
const setup=Function("ask","download","localStorage","window","readRecovery",source+`
    const community={hidden:true}, status=()=>{};
    let slots=emptySlots(),catalog=[],editing=null;

    return {exportKit,openKit,backupCoverage,read:()=>({slots,catalog}),
        init:profile=>{slots[2]={name:profile.name,profile}}};
`);
async function test(){
    const downloads=[],writes=[],prompts=[],memory=new Map();
    let answer=true;
    const events={dispatchEvent:()=>writes.push(JSON.parse(memory.get("attackshark-x98he-profiles-v3")))};
    const api=setup(async(...args)=>{prompts.push(args);return answer},data=>downloads.push(data),{
        getItem:key=>memory.get(key)??null,setItem:(key,value)=>memory.set(key,value),removeItem:key=>memory.delete(key)
    },events,()=>[{index:2,profile:{...sample,name:"Old"},at:100}]);
    api.init(sample);
    assert.match(api.backupCoverage(),/1, 2 e 4/);
    await api.exportKit();
    const kit=JSON.parse(JSON.stringify(downloads.pop()));
    assert.equal(kit.data.slots[2].name,"Work");
    assert.equal(kit.data.versions.length,1);
    answer=false;
    await api.openKit(kit);
    assert.match(prompts.at(-1)[1].join(" "),/Slot 3 · Work/);
    assert.equal(writes.length,0);
    assert.equal(api.read().catalog.length,0);
    const tampered=structuredClone(kit);
    tampered.data.slots[2].name="Changed";
    await assert.rejects(api.openKit(tampered),/verificação falhou/);
    assert.equal(writes.length,0);
    answer=true;
    await api.openKit(kit);
    assert.deepEqual(writes[0].map(s=>s.needsRestore),[false,false,true,false]);
    assert(api.read().catalog.some(item=>item.profile.name==="Old"));
    answer="slots";
    await api.exportKit();
    const legacy=downloads.pop();
    assert.equal(legacy.version,3);
    await api.openKit(legacy);
    for(const version of [1,2])await api.openKit({format:legacy.format,version,profiles:[sample],aliases:{2:"Work"}});
    assert(writes.every(data=>data[2].profile?.name==="Work"));
    await api.openKit({format:"attack-shark-x98-he-catalog",version:1,profiles:[{...sample,name:"Gallery"}]});
    assert.equal(writes.length,1);
    assert(api.read().catalog.some(item=>item.profile.name==="Gallery"));
    assert.equal(writes.length,1);
    const snapshot=Object.fromEntries(memory);
    await api.openKit(kit);
    assert.deepEqual(Object.fromEntries(memory),snapshot);
    await assert.rejects(api.openKit({...legacy,version:99}),/incompatível/);
    assert.equal(writes.length,1);
    console.log("PASS backup scope, verify before write, cancel, tamper, old formats, pending slots, catalog");
}
test().catch(error=>{console.error(error);process.exitCode=1});
