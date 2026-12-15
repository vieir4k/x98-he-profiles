const fs = require("fs"),
  assert = require("assert/strict");
const read = (name) =>
  fs.readFileSync(require("node:path").join(__dirname, "..", name), "utf8");
const patch = read("Instalar-Perfis.ps1"),
  panel = read("perfis.mjs");
const device = {
  isOnline: true,
  deviceType: { type: "keyboard", connect: "usb", id: 2964 },
  读取设备状态事件: "none_调用结束",
  恢复默认状态事件: "none_调用结束",
  KB改键设置: {
    当前按键层: 0,
    当前Fn按键层: 0,
    当前Fn系统: "win",
    所有Fn改键信息: [],
  },
};
const v = { getCurrentDevice: () => device },
  memory = new Map(),
  localStorage = {
    getItem: (k) => memory.get(k),
    setItem: (k, v) => memory.set(k, v),
    removeItem: (k) => memory.delete(k),
  };
const template = Array.from({ length: 512 }, (_, i) => i % 10);
let keys = template.slice(),
  writes = 0,
  fail = 0;
const driver = {
  dj: device,
  dev: {
    findIndexInDefaultMatrix: (key) => key,
    defaultFnMatrix: template,
    commonMsg: async () => new Uint8Array(64),
    FEA_CMD_GET_FN: 8,
    async _getFnKeyMatrix() {
      for (let i = 0; i < 8; i++) await this.commonMsg([8]);
      return keys.slice();
    },
    async setFnKeyConfigSimple({ original, value }) {
      writes++;
      if (fail === writes) return false;
      keys.splice(original * 4, 4, ...value);
      return true;
    },
    matrixToConfigValues: async () => [],
  },
  ___存储按键信息() {},
};
const api = Function(
  "v",
  "localStorage",
  "window",
  "Zi",
  "xe",
  "const x98Boot=null,x98RestoreRequests=new WeakMap(),x98LightingRequests=new WeakMap();" +
    patch.slice(
      patch.indexOf("const x98FnRequests="),
      patch.indexOf("function ProfileX98FnControls()"),
    ) +
    ";return {processX98FnPreset,requestX98FnPreset,x98FnDefaults,x98FnPreference}",
)(
  v,
  localStorage,
  { addEventListener() {}, dispatchEvent() {} },
  {
    changeArrToConfig: (value, original, index) => ({ value, original, index }),
  },
  { error: console.error },
);
async function apply(mode) {
  const req = api.requestX98FnPreset(device, mode);
  await api.processX98FnPreset(driver);
  return req;
}
(async () => {
  await api.processX98FnPreset(driver);
  assert.equal(writes, 4);
  assert.equal(memory.get(api.x98FnPreference), "on");
  await api.processX98FnPreset(driver);
  assert.equal(writes, 4);
  await apply("factory");
  assert.deepEqual(keys, template);
  assert.equal(writes, 8);
  api.x98FnDefaults.delete(device);
  await api.processX98FnPreset(driver);
  assert.equal(writes, 8);
  memory.clear();
  keys[58 * 4] = 99;
  api.x98FnDefaults.delete(device);
  await api.processX98FnPreset(driver);
  assert.equal(writes, 8);
  assert.equal(memory.get(api.x98FnPreference), "custom");
  const prev = keys.slice();
  fail = writes + 3;
  await assert.rejects(apply("profiles"));
  assert.deepEqual(keys, prev);
  await apply("profiles");
  assert.deepEqual(
    keys.slice(232, 248),
    [8, 0, 4, 0, 8, 0, 4, 1, 8, 0, 4, 2, 8, 0, 4, 3],
  );
  console.log(
    "PASS Fn default, single activation, disabled persisted, custom preserved, rollback, manual profile mode",
  );
  const source =
    panel.slice(
      panel.indexOf("const deviceId"),
      panel.indexOf("function importData("),
    ) +
    "const stopped=false,indexes=[0,1,2,3];" +
    panel.slice(
      panel.indexOf("    function assertActive"),
      panel.indexOf('    find("[data-capture]").onclick'),
    );
  let saved = null,
    deny = true,
    output = [],
    change = false;
  const profileApi = Function(
    "app",
    "localStorage",
    "requestX98Lighting",
    "requestX98Restore",
    "save",
    "ask",
    "status",
    "describeBackup",
    source + ";return {storeOnDevice,currentProfile}",
  )(
    v,
    localStorage,
    async (_, i, rgb) => {
      if (rgb) output.push("rgb");
      return {
        type: "LightOff",
        bright: 1,
        speed: 3,
        rgb: 0,
        dazzle: false,
        option: 1,
      };
    },
    async () => output.push("keys"),
    (i, p) => (saved = p),
    async () => {
      if (change) device.KB改键设置.当前按键层 = 1;
      return !deny;
    },
    () => {},
    () => [],
  );
  const snapshot = {
    configs: [2, 0, 3, 1].map((i) => ({
      profile: 0,
      sonProfile: i,
      configs: [{ id: i }],
    })),
    fnConfigs: [],
    磁轴: [],
  };
  memory.set("DeviceTest_02_2964", JSON.stringify(snapshot));
  const entry = { name: "Exemplo" };
  await profileApi.storeOnDevice(0, entry, null);
  assert.equal(saved, null);
  assert.equal(output.length, 0);
  deny = false;
  await profileApi.storeOnDevice(0, entry, null);
  assert.deepEqual(output, ["keys"]);
  assert.deepEqual(
    saved.profile.configValuesForAllSonProfiles.map((l) => l[0].id),
    [0, 1, 2, 3],
  );
  output = [];
  await profileApi.storeOnDevice(0, entry, saved.profile);
  assert.deepEqual(output, ["keys", "rgb"]);
  assert.equal(saved.needsRestore, false);
  output = [];
  change = true;
  await assert.rejects(profileApi.storeOnDevice(0, entry, saved.profile));
  assert.deepEqual(output, []);
  console.log(
    "PASS profile cancel, current, layer order, imported+RGB, slot change",
  );
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
