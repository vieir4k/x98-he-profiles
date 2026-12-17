const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const { spawnSync } = require("node:child_process");
const {EventEmitter, once} = require("node:events");
const {PassThrough} = require("node:stream");

const root = path.join(__dirname, "..");
const installer = fs.readFileSync(path.join(root, "Instalar-Perfis.ps1"), "utf8");
const from = installer.indexOf("function x98TestActuation(");
const end = installer.indexOf("function ProfileX98QuickTest()", from);
assert.ok(from >= 0 && end > from);
const {preview, connectFrame} = vm.runInNewContext(installer.slice(from, end) +
    "\n({preview:x98TestActuation, connectFrame:x98LiveTravel})");
const travel = value => ({ type: "行程设置", 行程按下: value });
assert.equal(preview(undefined), null);
assert.equal(preview(travel("2")), null);
assert.equal(preview(travel(-0.1)), null);
assert.equal(preview(travel(0.4)).mm, 0.4);
assert.equal(preview(travel(2)).mm, 2);
assert.equal(preview(travel(2)).keycap, 2);
assert.ok(preview(travel(2)).pitch < preview(travel(0.4)).pitch);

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
