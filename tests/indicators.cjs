const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const { spawnSync } = require("node:child_process");
const {EventEmitter, once} = require("node:events");
const {PassThrough} = require("node:stream");

const root = path.join(__dirname, "..");
const installer = fs.readFileSync(path.join(root, "Instalar-Perfis.ps1"), "utf8");
const soundStart = installer.indexOf("const x98SoundContacts=");
const from = installer.indexOf("function x98TestActuation(");
const end = installer.indexOf("function ProfileX98QuickTest()", from);
assert.ok(soundStart >= 0 && from > soundStart && end > from);
const {makeSound, travelImpacts} = vm.runInNewContext(installer.slice(soundStart, from) +
    "\n({makeSound:x98MakeKeySound,travelImpacts:x98TravelImpacts})");
const context = {
    sampleRate:48000,
    createBuffer(channels,length){
        assert.equal(channels,1);
        const samples=new Float32Array(length);
        return {getChannelData:()=>samples};
    }
};
const peak=kind=>{
    const samples=makeSound(context,kind,0).getChannelData(0);
    assert.ok(samples.every(Number.isFinite));
    assert.equal(Math.abs(samples[0]),0);
    assert.ok(Math.abs(samples.at(-1))<.001);
    return Math.max(...samples.map(Math.abs));
};
assert.ok(peak("bottom")>2*peak("actuation"));
assert.ok(peak("release")<peak("actuation"));
assert.ok(peak("bottom")<.08,"the light impact must stay below the previous peak");

const contacts=[];
const impacts=travelImpacts((key,kind,strength)=>contacts.push({key,kind,strength}));
const depths=(key,values)=>values.forEach(([at,depth])=>impacts.observe(key,depth,at,3.5));
depths("KeyA", [[10,.1],[24,1.75],[31,1.75],[40,0]]);
assert.deepEqual(contacts.map(({kind})=>kind),["release"],"a partial stroke must not produce a bottom hit");
contacts.length=0;
depths("KeyA", [[50,2],[75,3.43],[90,3.48],[101,3.45],[120,3.49],[140,3.45],[150,0]]);
assert.deepEqual(contacts.map(({kind})=>kind),["bottom","release"],"holding at the end must not retrigger the hit");
const soft=contacts[0].strength;
contacts.length=0;
depths("KeyD", [[170,2.5],[175,3.49],[220,2.8],[228,3.49]]);
assert.deepEqual(contacts.map(({kind})=>kind),["bottom","bottom"],"a new stroke can hit the bottom again before fully releasing");
assert.ok(contacts[0].strength>soft);
impacts.forget("KeyD");
impacts.reset();
depths("KeyD", [[230,0]]);
assert.equal(contacts.length,2,"expired samples must not sound like a key release");
const {preview, connectFrame, measuredDepth, keyInMotion, observeNativeTravel, nativeTravelListeners} =
    vm.runInNewContext(installer.slice(from, end) +
    "\n({preview:x98TestActuation,connectFrame:x98LiveTravel,measuredDepth:x98MeasuredDepth,keyInMotion:x98KeyInMotion,observeNativeTravel:x98ObserveNativeTravel,nativeTravelListeners:x98NativeTravelListeners})");
const travel = value => ({ type: "行程设置", 行程按下: value });
assert.equal(preview(undefined), null);
assert.equal(preview(travel("2")), null);
assert.equal(preview(travel(-0.1)), null);
assert.equal(preview(travel(0.4)).mm, 0.4);
assert.equal(preview(travel(2)).mm, 2);
assert.equal(preview(travel(2)).keycap, 2);
assert.ok(preview(travel(2)).pitch < preview(travel(0.4)).pitch);
assert.equal(measuredDepth(null,"KeyA",null),null);
assert.equal(measuredDepth(null,"KeyA",3.495),3.495);

const positions = new Map([["KeyA", 9], ["KeyD", 21]]);
const actuation = Array(128).fill(400);
actuation[9] = 20;
const live = Array(128).fill(0);
live[9] = 20;
live[21] = 100;
const frame = { schema: 1, model: 2964, firmware: 0x0502, source: "synthetic", ms: 200, slot: 1, actuation, live };
const sample = connectFrame(frame, positions);
assert.equal(sample.slot, 1);
assert.equal(sample.held.get("KeyA").point, 0.1);
assert.equal(sample.held.get("KeyD").mm, 0.5);
assert.equal(sample.held.get("KeyD").point, 2);
assert.equal(Object.hasOwn(sample.held.get("KeyD"), "triggered"), false);
assert.equal(connectFrame({...frame, firmware: 0x0503}, positions), null);
assert.equal(connectFrame({...frame, slot: 4}, positions), null);
assert.equal(connectFrame({...frame, live: [1, 2]}, positions), null);
assert.equal(connectFrame({...frame, stale:[9]},positions),null);
const release = connectFrame({...frame, live: live.map((value, index) => index === 21 ? 0 : value)}, positions);
assert.equal(keyInMotion(sample), "KeyD");
assert.equal(keyInMotion(release, sample), "KeyD");
const stale = connectFrame({...frame, stale: [21], live: live.map((value, index) => index === 21 ? 0 : value)}, positions);
assert.equal(keyInMotion(stale, sample), "");
assert.equal(measuredDepth(sample,"KeyD",null),.5);
assert.equal(measuredDepth(release,"KeyD",null),0);
assert.equal(measuredDepth(stale,"KeyD",null),null);

const fnPosition = 16;
const fnLive = Array(128).fill(0);
fnLive[fnPosition] = 210;
const fnSample = connectFrame({...frame, live:fnLive}, new Map([["Fn", fnPosition]]));
assert.equal(keyInMotion(fnSample), "Fn");
assert.equal(measuredDepth(fnSample, "Fn", null), 1.05);
const nativeEvents = [];
const observedDevice = {};
nativeTravelListeners.set(observedDevice, (position, value) => nativeEvents.push([position, value]));
observeNativeTravel(observedDevice, [5,27,210,0,fnPosition], 1.05);
observeNativeTravel(observedDevice, [5,27,0,0,fnPosition], 0);
observeNativeTravel(observedDevice, [5,3,210,0,fnPosition], 1.05);
observeNativeTravel(observedDevice, [5,27], 1.05);
observeNativeTravel(observedDevice, undefined, 1.05);
observeNativeTravel(observedDevice, [5,27,210,0,fnPosition], -1);
assert.deepEqual(nativeEvents, [[fnPosition,1.05],[fnPosition,0]]);


const nativeDevice = {isOnline:true, KB改键设置:{当前按键层:1}, 磁轴:{}};
let selectedDevice = nativeDevice;
let nativeCapture = false;
let report = 1.745;
let observedDepth;
let stopped = false;
let visibilityListener;
let tickNative;
let nativeClock=0;
const emittedNative=[];
nativeDevice.磁轴.所有按键=[{按键:"KeyA",行程设置:travel(.1)},{按键:"Enter",行程设置:travel(1.2)}];
const effects = [];
const OEM = {
    get 模拟测试_已开启(){ return nativeCapture; },
    set 模拟测试_已开启(value){ nativeCapture=value; },
    get 模拟测试数值(){ return report; }
};
const {verifyNativePanel, mapNative, observeNative} = vm.runInNewContext(installer.slice(from,end) +
    "\n({verifyNativePanel:X98NativeCourseInput,mapNative:x98TravelMaps,observeNative:x98ObserveNativeTravel})", {
    v:{getCurrentDevice:()=>selectedDevice,state_模拟测试:OEM},
    b:{state_模拟测试:OEM},
    ze:rate=>assert.equal(rate,true),
    h:{useRef:current=>({current}),useEffect:effect=>effects.push(effect)},
    performance:{now:()=>nativeClock},
    setInterval(run,ms){assert.equal(ms,16);tickNative=run;return 1;},
    clearInterval(id){assert.equal(id,1);tickNative=undefined;},
    CustomEvent:class {
        constructor(name,options){ this.name=name;this.detail=options.detail; }
    },
    window:{dispatchEvent(event){assert.equal(event.name,"x98-passive-key-travel");emittedNative.push(event.detail);}},
    document:{
        hidden:false,
        hasFocus:()=>true,
        addEventListener(name,handler){ assert.equal(name,"visibilitychange"); visibilityListener=handler; },
        removeEventListener(name,handler){ assert.equal(name,"visibilitychange"); assert.equal(handler,visibilityListener); }
    }
});
const mountNative = () => {
    verifyNativePanel({device:nativeDevice,slot:1,onReading:value=>{observedDepth=value},onStop:()=>{stopped=true}});
    return effects.splice(0).map(effect=>effect())[0];
};
const stopNewStream = mountNative();
assert.equal(nativeCapture,true);
assert.equal(observedDepth,1.745);
stopNewStream();
assert.equal(nativeCapture,false);
nativeCapture=true;
report=.005;
const stopExistingStream = mountNative();
assert.equal(observedDepth,.005);
stopExistingStream();
assert.equal(nativeCapture,true);
selectedDevice=null;
assert.equal(mountNative(),undefined);
assert.equal(stopped,true);
selectedDevice=nativeDevice;
nativeCapture=false;
mapNative.set(nativeDevice,new Map([["KeyA",9],["Enter",81]]));
verifyNativePanel({device:nativeDevice,slot:1,perKey:true,
    onReading:()=>assert.fail("Native per-key mode must not show the OEM aggregate"),onStop:()=>{stopped=true}});
const boundEffects=effects.splice(0).map(effect=>effect());
assert.equal(nativeCapture,true);
observeNative(nativeDevice,[5,27,0,0,9],.2);
tickNative();
assert.equal(emittedNative.at(-1).live[9],40);
assert.equal(emittedNative.at(-1).actuation[9],20);
nativeClock=32;
observeNative(nativeDevice,[5,27,0,0,9],1.75);
observeNative(nativeDevice,[5,27,0,0,81],3.5);
tickNative();
assert.equal(emittedNative.at(-1).live[9],350);
assert.equal(emittedNative.at(-1).live[81],700);
nativeDevice.KB改键设置.当前按键层=2;
const emittedCount=emittedNative.length;
observeNative(nativeDevice,[5,27,0,0,9],3.5);
tickNative();
assert.equal(emittedNative.length,emittedCount,"A slot change must stop publishing the previous profile");
for(const cleanup of boundEffects)cleanup?.();
assert.equal(emittedNative.at(-1),null);
assert.equal(tickNative,undefined);
assert.equal(nativeCapture,false);

if (process.platform === "win32") {
    const native = path.join(root, "Indicadores-Windows.cs").replaceAll("'", "''");
    const script = `
        $ErrorActionPreference = 'Stop'
        Add-Type -Path '${native}' -ReferencedAssemblies 'System.dll','System.Windows.Forms.dll'
        $state = [X98WindowsIndicators+State]::new()
        if ($null -ne $state.W -or $null -ne $state.OS) { throw 'State must start unknown' }
        if (!$state.Accept(5,3,1,1,32) -or $state.W -ne $true) { throw 'Expected W on' }
        if ($state.Accept(5,3,1,1,32) -or $state.Accept(5,3,3,1,32) -or $state.Accept(4,3,0,1,32)) {
            throw 'Duplicate or unverified report accepted'
        }
        if (!$state.Accept(5,3,2,2,32) -or $state.OS -ne $true -or $null -ne $state.W) { throw 'Expected Mac mode' }
        if ($state.Accept(5,3,1,1,32)) { throw 'Unverified W state in Mac mode' }
        if (!$state.Accept(5,3,0,2,32) -or $state.OS -ne $false) { throw 'Expected Windows mode' }
        if (!$state.Accept(5,3,0,1,32) -or $state.W -ne $false) { throw 'Expected W off' }
        $state.Reset()
        if ($null -ne $state.W -or $null -ne $state.OS) { throw 'Stale state after disconnect' }
        if (![X98WindowsIndicators]::IsTravelReport(5,27,9,350) -or
            [X98WindowsIndicators]::IsTravelReport(6,27,9,350) -or
            [X98WindowsIndicators]::IsTravelReport(5,3,9,350) -or
            [X98WindowsIndicators]::IsTravelReport(5,27,127,350)) { throw 'Bad travel format' }
    `;
    const executable = path.join(process.env.SystemRoot, "System32", "WindowsPowerShell", "v1.0", "powershell.exe");
    const result = spawnSync(executable, ["-NoProfile", "-NonInteractive", "-EncodedCommand",
        Buffer.from(script, "utf16le").toString("base64")], { encoding: "utf8", windowsHide: true, timeout: 15000 });
    assert.equal(result.status, 0, result.error?.message || result.stderr);
}

async function testStream() {
    const {createTravelStream} = await import("../tools/read-only/travel-stream.mjs");
    const stream = createTravelStream(frame);
    assert.ok(stream.accept({Milliseconds: 15, Position: 9, Counts: 80}));
    assert.ok(stream.accept({Milliseconds: 15, Position: 21, Counts: 200}));
    assert.equal(stream.accept({Milliseconds: 14, Position: 21, Counts: 0}), false);
    assert.equal(stream.accept({Milliseconds: 16, Position: 10, Counts: 800}), false);
    const together = stream.flush();
    assert.equal(together.live[9], 80);
    assert.equal(together.live[21], 200);
    assert.equal(connectFrame(together, positions).held.get("KeyD").point, 2);
    assert.equal(stream.flush(), null);
    assert.ok(stream.accept({Milliseconds: 30, Position: 9, Counts: 0}));
    assert.equal(stream.flush().live[21], 200);
    stream.reset();
    assert.equal(stream.flush(), null);
    assert.ok(stream.accept({Milliseconds: 1, Position: 9, Counts: 1}));
    assert.equal(stream.flush().live[21], 0);
    assert.ok(stream.accept({Milliseconds: 1000, Position: 21, Counts: 350}));
    const held = stream.flush(1000);
    assert.equal(held.live[9],1);
    assert.equal(held.live[21],350);
    const expired = stream.flush(1751);
    assert.equal(expired.live[9],0);
    assert.equal(expired.live[21],350);
    assert.deepEqual(expired.stale,[9]);
    assert.ok(connectFrame(expired,positions).withoutRecent.has("KeyA"));
    assert.ok(expired.ms>held.ms);
    assert.equal(stream.flush(1752),null);
    const inactive=stream.flush(2750);
    assert.equal(inactive.live[21],0);
    assert.deepEqual(inactive.stale,[9,21]);
    assert.ok(stream.accept({Milliseconds:2751,Position:9,Counts:0}));
    assert.deepEqual(stream.flush().stale,[21]);
}
async function testSession() {
    if(process.platform!=="win32") return;
    const {startLiveTravel} = await import("../tools/read-only/live-travel.mjs");
    for (const reason of ["slot", "device", "window", "invalid", "uncertain"]){
        const children=[];
        const statuses=[];
        const ui=new EventEmitter();
        const frames=[];
        const startProcess=(_exe,args)=>{
            const proc=new EventEmitter();
            proc.stdin=new PassThrough();
            proc.stdout=new PassThrough();
            proc.stderr=new PassThrough();
            proc.send=message=>proc.stdout.write(JSON.stringify(message)+"\n");
            children.push({args,proc});
            return proc;
        };
        const session=startLiveTravel({seconds:5, startProcess, onStatus:status=>statuses.push(status),
            onFrame:data=>{frames.push(data);if(data)ui.emit("frame",data)}});
        assert.equal(children.length,1);
        const observer=children[0].proc;
        observer.send({kind:"ready"});
        assert.equal(children.length,2);
        const controller=children[1].proc;
        assert.deepEqual(children[1].args.slice(-3),["-ObservePhysical","-Seconds","5"]);
        if(reason==="invalid") {
            controller.send({kind:"active"});
            assert.equal(statuses.some(item=>item.kind==="active"),false);
        } else {
            controller.send({...frame,kind:"profile",source:"physical"});
            controller.send({kind:"active"});
            observer.send({kind:"sample",Milliseconds:20,Position:9,Counts:119});
            observer.send({kind:"sample",Milliseconds:21,Position:21,Counts:150});
            const [data]=await once(ui,"frame");
            assert.equal(data.slot,1);
            assert.equal(data.live[9],119);
            assert.equal(data.live[21],150);
            if(reason==="window"||reason==="uncertain")void session.stop();
            else observer.send({kind:"invalidated",reason});
        }
        assert.equal(controller.stdin.writableEnded,true);
        assert.equal(frames.at(-1),null);
        if(reason!=="uncertain")controller.send({kind:"disabled"});
        if(reason!=="slot"&&reason!=="uncertain")controller.send({kind:"closed",reads:14});
        controller.emit("close",reason==="slot"||reason==="uncertain"?1:0);
        const done=await session.closed;
        assert.equal(done.streamDisabled,reason!=="uncertain");
        assert.equal(done.canStart,reason!=="uncertain");
        assert.equal(done.ok,reason!=="slot"&&reason!=="uncertain");
        assert.equal(done.reason,reason==="uncertain"?"window":reason);
        assert.equal(observer.stdin.writableEnded,true);
    }
}
testStream().then(testSession).then(() => console.log("PASS configured actuation, W/OS, per-key stream and protected shutdown"))
    .catch(error => { console.error(error); process.exitCode = 1; });
