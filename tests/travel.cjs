// Test the renderer used by the installer without opening a USB connection.
const assert = require("node:assert/strict");
const path = require("node:path");
const fs = require("node:fs");
const patch = fs.readFileSync(
  path.join(__dirname, "..", "Instalar-Perfis.ps1"),
  "utf8",
);
const begin = patch.indexOf("function x98Reading(");
const end = patch.indexOf("function X98Board()", begin);
assert.ok(begin > 0 && end > begin);
const node = () => ({
  dataset: {},
  style: {},
  children: [],
  classList: { toggle() {} },
  appendChild(el) {
    this.children.push(el);
    el.remove = () => this.children.splice(this.children.indexOf(el), 1);
  },
  setAttribute(k, v) {
    this[k] = String(v);
  },
});
const keys = Array.from({ length: 102 }, (_, i) => ({
  node: node(),
  number: node(),
  badge: node(),
  code: String(i),
  values: [],
  x: i * 46,
  y: 0,
  w: 40,
  h: 40,
}));
const magnets = keys.map(({ code }) => ({
  按键: code,
  轴体: "demo",
  行程设置: { type: "行程设置", 行程按下: 2, 行程抬起: 2.8 },
  RT: false,
  rt按下: 0.105,
  rt抬起: 0.2,
}));
const device = { 磁轴: { 所有按键: magnets } };
let advancedCodes = ["2"];
let bindingReads = 0;
const state = {
  getCurrentDevice: () => device,
  keyboardState: {
    keys: Object.fromEntries(keys.map(({ code }) => [code, {}])),
  },
  current键盘设置页SubpageIndex: 1,
  travelPrecision: 3,
  supportedSwitchTypes: ["demo"],
  轴体颜色字典: { demo: 1 },
  shouldSwitchBeDisplayed: true,
  get 高级键_当前绑定项() {
    bindingReads++;
    return [{ originalKeys: advancedCodes }];
  },
  getIs改键: () => false,
  getIs禁用: () => false,
  当前选中按键_多键: [],
};
const render = Function(
  "document",
  "e",
  "M",
  "x",
  "r",
  patch.slice(begin, end) + ";return x98RefreshBoard",
)(
  { createElementNS: node },
  state,
  String,
  { 磁轴设置: 1 },
  { setText: (el, value) => (el.textContent = value) },
);
const view = { keys, board: { root: node() } };
const values = (i) => keys[i].values.map((el) => el.textContent);
state.keyboardState.keys[0].isSelected = true;
magnets[1].RT = true;
render(view);
assert.equal(bindingReads, 1);
assert.deepEqual(values(0), ["2.00", "2.80"]);
assert.deepEqual(values(1), ["2.00", "0.105", "0.20"]);
assert.deepEqual(values(2), []);
assert.equal(keys[0].node.dataset.highlight, "selected");
const old = keys[0].values[0];
for (let k = 0; k < 20; k++) render(view);
assert.equal(bindingReads, 21);
assert.equal(keys[0].values[0], old);
assert.deepEqual(state.当前选中按键_多键, ["0"]);
magnets[1].RT = false;
magnets[0].行程设置.行程按下 = 0.1;
render(view);
assert.deepEqual(values(0), ["0.10", "2.80"]);
assert.equal(keys[1].node.children.length, 2);
advancedCodes.push("3");
render(view);
assert.deepEqual(values(3), []);
advancedCodes.pop();
render(view);
assert.deepEqual(values(3), ["2.00", "2.80"]);
state.isFnLayer = true;
state.系统按键 = new Set();
const scansBeforeFn = bindingReads;
render(view);
assert.equal(bindingReads, scansBeforeFn);
assert.deepEqual(values(2), ["2.00", "2.80"]);
state.isFnLayer = false;
state.current键盘设置页SubpageIndex = 0;
render(view);
assert.equal(view.travel, false);

state.current键盘设置页SubpageIndex = 1;
for (const key of keys) state.keyboardState.keys[key.code].isSelected = true;
const selected = ["100", "35"];
state.当前选中按键_多键 = selected;
const expected = [
  ...selected,
  ...keys.map(key => key.code).filter(code => !["2", "100", "35"].includes(code)),
];
render(view);
assert.equal(state.当前选中按键_多键, selected);
assert.deepEqual(selected, expected);
assert.equal(state.当前选中按键_单键, "101");
render(view);
assert.deepEqual(selected, expected);

console.log(
  "PASS 102 keys, travel precision, RT changes, ordered selection, advanced keys, DOM reuse",
);

const nativeCourse = new Function(
  patch.slice(patch.indexOf("const x98TravelMaps="), patch.indexOf("function X98Checkbox(")) +
    ";return {x98NativeTravelListeners,x98ObserveNativeTravel,x98NativeCourseFrames,x98LiveTravel,x98MeasuredDepth,x98KeyInMotion};",
)();
const nativePositions = new Map([["KeyA", 9], ["KeyD", 21], ["Enter", 81]]);
const nativeFrames = nativeCourse.x98NativeCourseFrames(nativePositions, new Map([["KeyA", .1], ["KeyD", 1.2]]), 2);
let nativeTime = 126000;
const ingest = (position, mm, command = 27) =>
  nativeCourse.x98ObserveNativeTravel(device, [5, command, 0, 0, position], mm);
nativeCourse.x98NativeTravelListeners.set(device, (position, depth) => nativeFrames.accept(position, depth, nativeTime));
ingest(10, 2.5);
ingest(9, 3.5, 28);
assert.equal(nativeFrames.flush(nativeTime), null, "Only known keys in travel reports may affect the test");
ingest(9, .275);
const firstNative = nativeCourse.x98LiveTravel(nativeFrames.flush(nativeTime), nativePositions);
assert.equal(firstNative.slot, 2);
assert.equal(firstNative.held.get("KeyA").point, .1);
assert.equal(nativeCourse.x98MeasuredDepth(firstNative, "KeyA", null), .275);
nativeTime += 32;
ingest(9, 1.75);
ingest(21, .73);
ingest(81, 3.5);
const secondNative = nativeCourse.x98LiveTravel(nativeFrames.flush(nativeTime), nativePositions);
assert.equal(nativeCourse.x98KeyInMotion(secondNative, firstNative), "Enter");
assert.deepEqual(Array.from(secondNative.held, ([key, value]) => [key, value.mm]), [
  ["KeyA", 1.75], ["KeyD", .73], ["Enter", 3.5],
]);
assert.equal(secondNative.held.get("Enter").point, undefined, "A missing setting must not become a zero-point reading");
nativeTime += 32;
ingest(81, 0);
const releasedNative = nativeCourse.x98LiveTravel(nativeFrames.flush(nativeTime), nativePositions);
assert.equal(nativeCourse.x98MeasuredDepth(releasedNative, "Enter", null), 0);
assert.equal(nativeCourse.x98MeasuredDepth(releasedNative, "KeyD", null), .73, "Enter release must preserve held D");
const staleNative = nativeCourse.x98LiveTravel(nativeFrames.flush(nativeTime + 1750), nativePositions);
assert.equal(nativeCourse.x98MeasuredDepth(staleNative, "KeyD", null), null, "Expired samples must not look like releases");
nativeCourse.x98NativeTravelListeners.delete(device);
ingest(81, 3);
assert.equal(nativeFrames.flush(nativeTime + 1800), null, "Leaving the test must detach the native observer");

// Group edits are a patch. Changing actuation keeps each key's release, dead zones and Rapid Trigger.
const planBegin = patch.indexOf("const x98ActuationFields=");
const planEnd = patch.indexOf("function X98ActuationField(", planBegin);
assert.ok(planBegin > 0 && planEnd > planBegin);
const planX98Actuation = new Function(patch.slice(planBegin, planEnd) + "\nreturn planX98Actuation;")();

const sampleGroup = [
  { 按键: "KeyA", 行程设置: { 行程按下: 0.1, 行程抬起: 0.4, 死区: 0.2 }, RT: false, rt按下: 0.2, rt抬起: 0.3 },
  { 按键: "KeyD", 行程设置: { 行程按下: 1.2, 行程抬起: 1.6, 死区: 0.1 }, RT: true, rt按下: 0.4, rt抬起: 0.5 },
];
const originalGroup = structuredClone(sampleGroup);
const changedActuation = planX98Actuation(sampleGroup, { press: 0.8, unknown: 1 });
assert.deepEqual(changedActuation.map(({ changes }) => changes), [[["press", 0.8]], [["press", 0.8]]]);
assert.deepEqual(sampleGroup, originalGroup, "Planning must not change the live model");
assert.deepEqual(planX98Actuation(sampleGroup, {}), []);
assert.deepEqual(planX98Actuation(sampleGroup, { release: NaN }), []);
assert.deepEqual(planX98Actuation(sampleGroup, { rapid: true }, { rtPress: 0.1, rtRelease: 0.1 }), [
  { key: sampleGroup[0], changes: [["rapid", true]] },
]);
assert.deepEqual(planX98Actuation(sampleGroup, { rapid: false }), [
  { key: sampleGroup[1], changes: [["rapid", false]] },
]);
const noSensitivity = { ...sampleGroup[0], rt按下: 0, rt抬起: 0 };
assert.deepEqual(planX98Actuation([noSensitivity], { rapid: true }, { rtPress: 0.1, rtRelease: 0.1 })[0].changes,
  [["rapid", true], ["rtPress", 0.1], ["rtRelease", 0.1]]);
console.log("PASS mixed group changes retain each key's untouched fields and initialize only missing RT sensitivities");

async function checkCalibrationHandoff(){
  const begin=patch.indexOf("const x98CalibrationSessions=");
  const end=patch.indexOf("function ProfileX98QuickTest(",begin);
  const device={deviceType:{id:2964,connect:"usb"},isOnline:true,磁轴:{模拟测试_是否开始:false},light:{lightType:"LightOff"}};
  const log=[],preview={};
  let deliver;
  const driver={dj:device,prev模拟测试开关:true,dev:{async setJiaoZhunKaiGuan(on,callback){
    log.push(on?"start":"finish");
    if(on)deliver=callback;
  }}};
  const {startX98Calibration,processX98Calibration,x98CalibrationResult}=Function("window","v","ue","Me",
    patch.slice(begin,end)+";return {startX98Calibration,processX98Calibration,x98CalibrationResult}")(
    preview,{getCurrentDevice:()=>device},{hidCodeMapHtmlCode:hid=>({4:"KeyA",5:"KeyB",6:"KeyC",7:"KeyD"})[hid]??"Reserved"},
    {async stopLight(){log.push("light off")},async startLight(){log.push("light resumed")}}
  );
  const physicalKeys=new Set(["KeyA","KeyB","KeyC","KeyD"]);
  preview.x98Preview={transport:"snapshot-only"};
  assert.equal(startX98Calibration(device,physicalKeys),undefined);
  delete preview.x98Preview;
  assert.equal(startX98Calibration(device,new Set()),undefined);
  const cancelled=startX98Calibration(device,physicalKeys);
  cancelled.stop=true;
  await processX98Calibration(driver);
  assert.deepEqual(log,[]);
  const session=startX98Calibration(device,physicalKeys);
  await processX98Calibration(driver);
  assert.equal(session.phase,"starting");
  assert.deepEqual(log,[]);
  driver.prev模拟测试开关=false;
  await processX98Calibration(driver);
  assert.deepEqual(log,["light off","start"]);
  assert.equal(session.phase,"running");
  deliver([{original:4,index:0,行程值:150},...Array.from({length:127},()=>({original:0,index:0,行程值:300}))]);
  assert.equal(session.frame.total,4);
  assert.equal(session.frame.motion.get("KeyA").fraction,.5);
  assert.equal(session.frame.motion.has("Reserved"),false);
  assert.equal(session.frame.completed.size,0);
  deliver([{original:4,index:0,行程值:300},{original:5,index:0,行程值:225},
    {original:7,index:0,行程值:305}]);
  deliver([{original:4,index:0,行程值:0}]);
  assert.equal(session.frame.motion.size,0);
  assert.ok(session.frame.completed.has("KeyA"));
  assert.equal(session.frame.readings.get("KeyD").last,305,"An omitted key cannot confirm return to rest");
  session.stop=true;
  await processX98Calibration(driver);
  assert.deepEqual(log,["light off","start","finish","light resumed"]);
  assert.equal(session.phase,"done");
  const result=x98CalibrationResult({...session,startedAt:1000,endedAt:12700});
  assert.deepEqual(result,{total:4,completed:2,rested:1,short:[{code:"KeyB",percent:75}],
    withoutRest:["KeyD"],unseen:["KeyC"],seconds:12});
  const onlyGood=x98CalibrationResult({...session,physicalKeys:new Set(["KeyA"]),
    frame:{...session.frame,completed:new Set(["KeyA"])}});
  assert.equal(onlyGood.completed,1);
  assert.equal(onlyGood.rested,1);
  assert.equal(onlyGood.short.length+onlyGood.withoutRest.length+onlyGood.unseen.length,0);
  console.log("PASS calibration result, full travel, explicit rest, weak travel, missing samples and elapsed time");
}
checkCalibrationHandoff().catch(error=>{console.error(error);process.exitCode=1});

// Skin the native progress elements in place. Reject partial or unrelated layouts.
{
  const mounts = [], engravings = [];
  const mount = Function("x98MountStarBlack","x98EngraveKey",
    patch.slice(patch.indexOf("function x98MountCalibration("),patch.indexOf("let x98SurfaceId=")) +
    ";return x98MountCalibration")(root=>mounts.push(root),k=>engravings.push(k));
  const root = {}, nodes = {};
  for (let i=0;i<102;i++) {
    const text={}, progress=Object.freeze({after:label=>assert.equal(label,text)});
    const face={classList:new Set(),getAttribute:key=>({x:0,y:55,width:42,height:42})[key]};
    nodes[i===0?"Escape":"Key"+i] = {classList:new Set(),querySelector:selector=>
      ({"rect:not([id])":face,"rect[id]":progress,text})[selector]};
  }
  mount(root,{...nodes,Escape:{querySelector:()=>null}});
  assert.equal(engravings.length,0);
  mount(root,nodes);
  assert.deepEqual(mounts,[root]);
  assert.equal(engravings.length,102);
  assert.equal(engravings[0].h,42);
  assert.ok(nodes.Escape.classList.has("x98-star-black-accent"));
  assert.ok(nodes.Key1.querySelector("rect:not([id])").classList.has("x98-keycap-face"));
}
