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
