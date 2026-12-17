const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { deflateRawSync } = require("node:zlib");
const { ui } = require("./helpers/community-fixture.cjs");
const read = file => fs.readFileSync(path.join(__dirname, "..", file), "utf8");
const patch = read("Instalar-Perfis.ps1"), panel = read("perfis.mjs");
function section(text, start, end) {
    const a = text.indexOf(start), b = text.indexOf(end, a);
    assert(a >= 0 && b > a, start);
    return text.slice(a,b);
}
async function testCompatiblePages() {
    const paging = Function(section(patch, "function createX98ProfileFeed(", "async function displayX98CommunityPage(") +
        "return {createX98ProfileFeed,readX98CompatiblePage}")();
    const feed = paging.createX98ProfileFeed();
    const rawPages = [[], [], [], [1,2,3,4], [4,5,6,7,8,9,10], [11,12]];
    const calls = [], shown = [];
    const read = async index => {
        calls.push(index);
        return {signature:String(index),more:index<rawPages.length,items:rawPages[index-1].map(id=>({id}))};
    };
    const page = index => paging.readX98CompatiblePage(feed,index,read,()=>true,rows=>shown.push(rows.map(row=>row.id)));
    assert.equal((await page(1)).more,true);
    assert.deepEqual(shown[0],[1,2,3,4]);
    assert.deepEqual(shown.at(-1),[1,2,3,4,5,6,7,8,9,10]);
    assert.equal((await page(2)).more,false);
    assert.deepEqual(shown.at(-1),[11,12]);
    await page(1);
    assert.deepEqual(calls,[1,2,3,4,5,6]);
}

async function test() {
    await testCompatiblePages();
    const device = {deviceType:{type:"keyboard", id:2964,connect:"usb"},isOnline:true,KB改键设置:{当前按键层:2}};
    const app = {getCurrentDevice:()=>device, currentUser:{}, currentHomePageIndex:5};
    const state = new Map(), writes = [];
    const localStorage = {getItem:key=>state.get(key)??null, setItem:(key,value)=>state.set(key,value), removeItem:key=>state.delete(key)};
    const config = {
        name:"Work", deviceType:{id:2964}, value:[{original:4,type:"ConfigNormal",value:6}],
        lighting:{type:"LightOff",bright:2,speed:0,option:0,dazzle:false,rgb:0}
    };
    const initialKeys=[{original:4,type:"ConfigNormal",value:4}];
    let hardware={value:initialKeys,configValuesForAllSonProfiles:[initialKeys,[],[],[]],
        magnetismModes:[{original:4,index:0,travel:2}]};
    const row = data => ({image:{bit_image:{screen_type:"config:AttackShark",title:"Work"}},
        data:deflateRawSync(Buffer.from(JSON.stringify(data)))});
    let accept = false, switchSlot = false, prompt;
    const routes = Function("v", section(patch,"let x98ProfileTarget,","function selectX98Slot(")+
        "x98LocalPageIndex=4;return {openX98Publication,takeX98Publication}") (app);
    const code = section(patch,"function decodeProfileX98Record","async function publishX98Profile")+
        section(panel,"const deviceId","function download(")+
        section(panel,"function describeBackup","export function activateSlot")+
        "const stopped=false;let slots,catalog=[];"+
        section(panel,"    function save(index, item)", "    function exportOne")+
        section(panel,"    function assertActive","    async function resetSlot")+
        "return {init:async()=>slots=await readSlots(),importPublication,readRecovery}";
    const api = Function("app","window","localStorage","paths","records","ui","ask","status",
        "requestX98Snapshot","requestX98Lighting","requestX98Restore",code)(
        app,new EventTarget(),localStorage,{DBPATH:{}},{getAllItems:async()=>[]},ui,
        async (...args)=>{prompt=args;if(switchSlot)device.KB改键设置.当前按键层=1;return accept;},
        ()=>{},async ()=>structuredClone(hardware),
        async (_,i,rgb)=>{if(rgb)writes.push(["rgb",i]);return config.lighting;},
        async (_,i,profile,progress,expect)=>{
            const layers=[profile.value,...profile.configValuesForAllSonProfiles.slice(1,4)];
            await expect({layers});
            writes.push([profile.name,i]);
            hardware={...hardware,value:layers[0],
                configValuesForAllSonProfiles:hardware.configValuesForAllSonProfiles.map((layer,index)=>layers[index]??layer)};
        }
    );
    await api.init();
    assert.equal(state.size,0);
    const request = (data=config)=>{
        routes.openX98Publication(row(data));
        assert.equal(app.currentHomePageIndex,4);
        const payload=routes.takeX98Publication();
        assert.equal(routes.takeX98Publication(),undefined);
        return payload;
    };
    await api.importPublication(request());
    assert.equal(prompt[2],"Aplicar “Work” no slot 3?");
    assert.equal(prompt[5],"Aplicar no teclado");
    assert.match(prompt[0],/Comunidade/);
    assert.equal(state.size,0);
    assert.deepEqual(writes,[]);
    accept=true;
    await assert.rejects(api.importPublication(request({...config,fn:true})),/perfil de teclado/);
    await assert.rejects(api.importPublication(request({...config,deviceType:{id:0}})),/X98 HE/);
    await assert.rejects(api.importPublication({...request(),bytes:Buffer.from("bad")}),/ler a publicação/);
    app.currentUser=null;
    assert.throws(()=>request(),/conta/);
    app.currentUser={};
    device.deviceType.connect="bt";
    assert.throws(()=>request(),/USB/);
    device.deviceType.connect="usb";
    switchSlot=true;
    await assert.rejects(api.importPublication(request()),/slot ativo/);
    assert.equal(state.size,0);
    assert.deepEqual(writes,[]);
    switchSlot=false;
    device.KB改键设置.当前按键层=2;
    await api.importPublication(request());
    assert.deepEqual(writes,[["Work",2],["rgb",2]]);
    const slots=JSON.parse(state.get("attackshark-x98he-profiles-v3"));
    assert.deepEqual(slots.map(item=>item.profile?.name??null),[null,null,"Work",null]);
    assert.equal(slots[2].needsRestore,false);
    assert.deepEqual(slots[2].profile.lighting,config.lighting);
    assert.equal(api.readRecovery()[0].profile.value[0].value,4);
    await api.importPublication(request({...config,lighting:undefined}));
    assert.equal(prompt[3].rgbChanged,true);
    assert.deepEqual(writes.slice(2),[["Work",2]]);
    console.log("PASS fresh PC, compressed publication, cancel, account, USB, slot lock, recovery and legacy RGB");
}
test().catch(error=>{console.error(error);process.exitCode=1});
