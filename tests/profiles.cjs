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
  assert.equal(writes, 0);
  assert.equal(memory.get(api.x98FnPreference), "off");
  await apply("profiles");
  assert.equal(writes,4);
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
    "PASS Fn opt-in, single activation, disabled persisted, custom preserved, rollback, manual profile mode",
  );
  const source =
    panel.slice(
      panel.indexOf("const deviceId"),
      panel.indexOf("function importData("),
    ) +
    panel.slice(panel.indexOf("function canonical"),panel.indexOf("function addToCatalog(")) +
    panel.slice(panel.indexOf("const magneticFields"),panel.indexOf("export function activateSlot(")) +
    panel.slice(panel.indexOf("function catalogProfile"),panel.indexOf("function readCatalog")) +
    "const stopped=false,indexes=[0,1,2,3];" +
    panel.slice(
      panel.indexOf("    function assertActive"),
      panel.indexOf('    const recoveryDialog = find("[data-recovery-dialog]")'),
    );
  let confirmation;
  let saved = null,
    deny = true,
    output = [],
    change = false;
  const mockLight={type:"LightOff",bright:1,speed:3,rgb:0,dazzle:false,option:1};
  const initialKeys=[{original:4,type:"ConfigNormal",value:4}];
  let hardware={value:initialKeys,configValuesForAllSonProfiles:[initialKeys,[],[],[]],
    magnetismModes:[{original:4,index:0,travel:2}]};
  const profileApi = Function(
    "app",
    "localStorage",
    "requestX98Lighting",
    "requestX98Snapshot",
    "requestX98Restore",
    "readX98ConfiguredRate",
    "save",
    "ask",
    "status",
    "describeBackup",
    "defaultName",
    "crypto",
    source + ";return {storeOnDevice,currentProfile,compareProfiles,readRecovery,keepRecovery,safeProfile}",
  )(
    v,
    localStorage,
    async (_, i, rgb) => {
      if (rgb) output.push("rgb");
      return mockLight;
    },
    async () => structuredClone(hardware),
    async (_,i,profile,progress,expect) => {
      const layers=[profile.value,...profile.configValuesForAllSonProfiles.slice(1,4)];
      await expect({layers});
      if(profile.reportRate!==undefined)output.push("rate:"+profile.reportRate);
      output.push("keys");
      hardware={...hardware,value:layers[0],configValuesForAllSonProfiles:layers};
      if(profile.reportRate!==undefined)hardware.reportRate=profile.reportRate;
    },
    () => hardware.reportRate,
    (i, p) => (saved = p),
    async (...args) => {
      confirmation = args;
      if (change) device.KB改键设置.当前按键层 = 1;
      return !deny;
    },
    () => {},
    () => [],
    index => "Perfil " + (index + 1),
    require("node:crypto").webcrypto,
  );
  const snapshot = {
    configs: [2, 0, 3, 1].map((i) => ({
      profile: 0,
      sonProfile: i,
      configs: [{ id:i,original:4,type:"ConfigNormal",value:4+i }],
    })),
    fnConfigs: [],
    磁轴: [],
  };
  memory.set("DeviceTest_02_2964", JSON.stringify(snapshot));
  const entry = { name: "Exemplo" };
  await profileApi.storeOnDevice(0, entry, null);
  assert.equal(saved, null);
  assert.match(confirmation[0], /ajustes do app/);
  assert.equal(confirmation[2], 'Salvar “Exemplo” no slot 1?');
  assert.equal(confirmation[3].rgbChanged, false);
  assert.equal(output.length, 0);
  assert.equal(profileApi.readRecovery().length,0);
  const expectsRate={name:"Exemplo",value:initialKeys,magnetismModes:[],configValuesForAllSonProfiles:[initialKeys,[],[],[]],reportRate:8000};
  await profileApi.storeOnDevice(0,entry,expectsRate);
  assert.match(confirmation[1].at(-1),/taxa USB global atual está sem confirmação/);
  assert.equal(output.length,0);
  assert.equal(profileApi.readRecovery().length,0);
  deny = false;
  await profileApi.storeOnDevice(0, entry, null);
  assert.deepEqual(output, ["keys"]);
  assert.equal(profileApi.readRecovery()[0].profile.magnetismModes[0].travel,2);
  assert.deepEqual(
    saved.profile.configValuesForAllSonProfiles.map((l) => l[0].id),
    [0, 1, 2, 3],
  );
  output = [];
  await profileApi.storeOnDevice(0, entry, saved.profile);
  assert.deepEqual(output, ["keys", "rgb"]);
  assert.match(confirmation[0], /cópia do PC/);
  assert.equal(saved.needsRestore, false);
  const before = profileApi.readRecovery()[0].profile;
  const after = {...before, value:[{original:4,type:"ConfigNormal",value:5}],
    lighting:undefined, magnetismModes:[{original:4,index:0,travel:1}]};
  const comparison = profileApi.compareProfiles(before,after);
  assert.equal(comparison.rgbChanged,true);
  assert.equal(profileApi.compareProfiles(before,{...before,lighting:{...before.lighting,bright:2}}).rgbChanged,true);
  assert.equal(comparison.mapping.length,1);
  assert.equal(comparison.magnetic.length,1);
  assert.match(comparison.rgb,/não inclui RGB/);
  assert.match(profileApi.compareProfiles({...before,lighting:undefined},before).rgb,/indisponível/);
  const archive = [1,2,3,4].reduce((list, travel) => profileApi.keepRecovery(list,0,{
    ...before,magnetismModes:[{original:4,index:0,travel}]
  }),[]);
  assert.deepEqual(archive.map(item=>item.profile.magnetismModes[0].travel),[4,3,2]);
  output = [];
  await profileApi.storeOnDevice(0,entry,expectsRate);
  assert.deepEqual(output,["keys"]);
  assert.equal(expectsRate.reportRate,8000,"keep the legacy backup intact");
  assert.equal(saved.profile.reportRate,8000,"retain the stored rate even when the current rate cannot be verified");
  assert.equal(hardware.reportRate,undefined);
  output = [];
  hardware.reportRate=1000;
  await profileApi.storeOnDevice(0,entry,null);
  assert.deepEqual(output,["keys"],"saving a profile must not send a rate change");
  assert.equal(saved.profile.reportRate,1000);
  assert.equal(confirmation[3].rateChange,null);
  output = [];
  await profileApi.storeOnDevice(0,entry,expectsRate);
  assert.deepEqual(confirmation[3].rateChange,{from:1000,to:8000});
  assert.deepEqual(output,["rate:8000","keys"],"restoring a confirmed, different rate changes the device");
  assert.equal(hardware.reportRate,8000);
  assert.equal(saved.profile.reportRate,8000);
  output = [];
  await profileApi.storeOnDevice(0,entry,expectsRate);
  assert.deepEqual(output,["keys"],"already-matching rate needs no write");
  output = [];
  change = true;
  await assert.rejects(profileApi.storeOnDevice(0, entry, saved.profile));
  assert.deepEqual(output, []);
  const fnLayers = [{fnSys:"win",profile:0,configs:[{original:58,type:"ConfigNormal",value:4}]}];
  const fnOriginal = {deviceType:{id:2964},name:"Perfil Fn",value:initialKeys,fnLayers};
  assert.deepEqual(profileApi.safeProfile(JSON.parse(JSON.stringify(fnOriginal))).fnLayers,fnLayers);
  assert.equal(profileApi.safeProfile({...fnOriginal,fnLayers:undefined}).fnLayers,undefined);
  assert.throws(()=>profileApi.safeProfile({...fnOriginal,fnLayers:[...fnLayers,...fnLayers]}),/incompatível/);
  const labelSource = panel.slice(panel.indexOf("function slotBackupLabel"), panel.indexOf("export function mountProfiles"));
  const label = Function(labelSource + "; return slotBackupLabel")();
  assert.equal(label({}), "Sem cópia no PC");
  assert.equal(label({profile:{}}), "Cópia no PC · Sem RGB");
  assert.equal(label({profile:before}), "Cópia no PC · Com RGB");
  assert.equal(label({profile:before,needsRestore:true}), "Pronto para gravar · Com RGB");
  assert.equal(panel.match(/<button[^>]*data-origin="arts"/g)?.length, 1);
  assert.doesNotMatch(panel, /data-my-shares/);
  for (const tab of ["copies", "history", "archive"]) assert.ok(panel.includes(`data-tab="${tab}"`));
  assert.doesNotMatch(panel,/data-view-published/);
  const routeSource=patch.slice(patch.indexOf("let x98ProfileTarget,"),patch.indexOf("function selectX98Slot("));
  const ui={currentUser:{},currentHomePageIndex:4};
  const routing=Function("v",routeSource+`
    x98LocalPageIndex=4; x98CommunityPageIndex=5;
    return {openX98Community,readX98CommunityView,clearX98CommunityView,openX98ProfileDownloads,
      downloadsRequested:()=>x98ProfileDownloads};
  `)(ui);
  routing.openX98Community("new");
  assert.equal(ui.currentHomePageIndex,5);
  assert.equal(routing.readX98CommunityView(),"new");
  routing.clearX98CommunityView("new");
  assert.equal(routing.readX98CommunityView(),undefined);
  routing.openX98Community("arts");
  assert.equal(routing.readX98CommunityView(),"arts");
  routing.openX98ProfileDownloads();
  assert.equal(ui.currentHomePageIndex,4);
  assert.equal(routing.downloadsRequested(),true);
  ui.currentUser=null;
  assert.throws(()=>routing.openX98Community("arts"),/Entre na sua conta/);
  console.log("PASS profile writes, RGB import, slot changes and Community navigation");
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
