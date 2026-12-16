const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const code=fs.readFileSync(path.join(__dirname,'..','Instalar-Perfis.ps1'),'utf8');
const section=code.slice(code.indexOf('function createX98SwitchService()'),code.indexOf('window.x98SwitchService=createX98SwitchService()'));
const store=new Map();
const device={isOnline:true,deviceType:{id:2964,connect:'usb'},KB改键设置:{当前按键层:0}};
const app={getCurrentDevice:()=>device,宏编辑:{isRecord:'stop'}};
const ui=new EventTarget(),writes=[],slots=new WeakMap([[device,0]]);
const local={getItem:key=>store.get(key),setItem:(key,value)=>store.set(key,value)};
const confirm=index=>{slots.set(device,index);device.KB改键设置.当前按键层=index;ui.dispatchEvent(new CustomEvent("attackshark-x98he-profile-confirmed",{detail:{device,index}}))};
const switcher={activateSlot:async index=>{writes.push(index);confirm(index)}};
const factories=Function("window","v","localStorage","x98ConfirmedSlots","actions","document",`
const x98Boot=false,x98RestoreRequests=new WeakMap(),x98FnRequests=new WeakMap(),x98SnapshotRequests=new WeakMap(),x98LightingRequests=new WeakMap();
${section.replace('const m=await import("./perfis-x98he.mjs")','const m=actions').replace('    let seenSlot=null;', '    window.send=async n=>{last=n;await evaluateRule(n)};let seenSlot=null;').replace('if(!rules.enabled||child)return;', 'return;')}
return createX98SwitchService();
`)(ui,app,local,slots,switcher,{querySelector:()=>null});
(async()=>{
    assert(!factories.read().enabled);
    assert.throws(()=>factories.configure(["a.exe","A.exe","",""],true));
    assert.throws(()=>factories.configure(["x.exe & start bad.exe","","",""],true));
    confirm(0);factories.configure(["","a.exe","b.exe",""],true);
    await ui.send("a.exe");await ui.send("a.exe");await ui.send("b.exe");await ui.send("other.exe");
    assert.deepEqual(writes,[1,2,0]);
    ui.x98Operation=true;await ui.send("a.exe");assert.deepEqual(writes,[1,2,0]);factories.pause();ui.x98Operation=false;
    factories.configure(["","a.exe","",""],true);await ui.send("a.exe");confirm(3);await ui.send("other.exe");
    assert.equal(factories.read().enabled,false);assert.deepEqual(writes,[1,2,0,1]);
    console.log('PASS automation opt-in, duplicate rules, restore, manual override, operation lock');
})().catch(error=>{console.error(error);process.exitCode=1});
