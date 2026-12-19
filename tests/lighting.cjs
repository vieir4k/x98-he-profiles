
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const installer = fs.readFileSync(path.join(__dirname, '..', 'Instalar-Perfis.ps1'), 'utf8');
const start = installer.indexOf('const x98LightGroups={');
const end = installer.indexOf('function useX98LightPaint(){', start);
assert.ok(start >= 0 && end > start);
const context = vm.createContext({});
vm.runInContext(installer.slice(start, end), context);
const presets = vm.runInContext('x98GameLighting', context);
const paint = vm.runInContext('paintX98LightKeys', context);
const captureHistory = vm.runInContext('captureX98LightingHistory', context);
const restoreHistory = vm.runInContext('restoreX98LightingHistory', context);

async function verifyPresetReplacement() {
    const keys = Object.fromEntries([...new Set(['F12', ...presets.flatMap(preset => [...preset.keys])])]
        .map(code => [code, { keyColor: 0 }]));
    keys.Digit5.keyColor = 0x112233;
    keys.F12.keyColor = 0x445566;
    const editor = {
        penColor: 0xffd634,
        totalFrames: [{ colors: {} }, { colors: {} }],
        currentIndex: 0,
        undoList: [],
        addUndoList() { this.undoList.push(captureHistory(this)); },
        syncKeyboardColorsToCurrentFrame() {
            this.totalFrames[this.currentIndex].colors = Object.fromEntries(
                Object.entries(keys).map(([code, key]) => [code, key.keyColor]));
        }
    };
    const paintGame = (name) => paint({codes: presets.find(preset => preset.name === name).keys,
        keys, editor, isCurrent: () => true, replacePreset: true});
    const otherFrame = editor.totalFrames[1];

    await paintGame('CS2');
    assert.equal(keys.Digit5.keyColor, 0xffd634);
    editor.penColor = 0x123456;
    await paintGame('Valorant');
    assert.equal(keys.Digit5.keyColor, 0x112233, 'restore the original color of a CS2-only key');
    assert.equal(keys.KeyC.keyColor, 0x123456, 'paint a Valorant-only key');
    assert.equal(keys.KeyW.keyColor, 0x123456, 'recolor a key shared by both games');
    assert.equal(keys.F12.keyColor, 0x445566, 'preserve a key outside both presets');
    assert.deepEqual(otherFrame.colors, {}, 'only paint the selected frame');

    const redo = captureHistory(editor);
    restoreHistory(editor, editor.undoList.pop());
    for (const [code, rgb] of Object.entries(editor.totalFrames[editor.currentIndex].colors)) keys[code].keyColor = rgb;
    await paintGame('LoL');
    assert.equal(keys.KeyG.keyColor, 0, 'remove CS2-only color after undo');
    restoreHistory(editor, redo);
    for (const [code, rgb] of Object.entries(editor.totalFrames[editor.currentIndex].colors)) keys[code].keyColor = rgb;
    keys.KeyC.keyColor = 0x876543;
    await paint({codes: ['KeyX'], keys, editor, isCurrent: () => true});
    await paintGame('LoL');
    assert.equal(keys.KeyC.keyColor, 0x876543, 'keep manual painting applied after the last preset');
    assert.equal(keys.KeyX.keyColor, 0x123456, 'keep an explicit group paint, even in the same color');
    assert.equal(keys.KeyG.keyColor, 0, 'remove Valorant-only color after redo');
    await paintGame('Valorant');
    assert.equal(keys.Digit7.keyColor, 0, 'keep replacing presets during repeated changes');
}

async function verifySlotLighting() {
    const effect = { type:'LightUserPicture', bright:4, speed:2, rgb:0, dazzle:false, option:0 };
    const color = rgb => [{ hid:4, index:0, rgb }];
    const device = {
        isOnline:true,
        deviceType:{ id:2964, connect:'usb', lightLayout:{ types:[effect] } },
        light:{ lightType:effect.type }, KB改键设置:{ 当前按键层:0 },
        恢复默认状态事件:'none_调用结束', 读取设备状态事件:'none_调用结束'
    };
    let physicalSlot = 0, actual = effect, picture = color(0xff0000), rejected = false, writes = 0;
    const storage = new Map(), events = new Map(), errors = [];
    let now = 0;
    const app = { getCurrentDevice:() => device };
    const window = {
        addEventListener:(event, action) => events.set(event, action),
        dispatchEvent:event => events.get(event.type)?.(event)
    };
    class CustomEvent {
        constructor(type, { detail }) { Object.assign(this, { type, detail }); }
    }
    const localStorage = {
        getItem:key => storage.get(key) ?? null,
        setItem:(key, value) => storage.set(key, value),
        removeItem:key => storage.delete(key)
    };
    const source = installer.slice(installer.indexOf('function requestX98Lighting('), installer.indexOf('function ProfileX98Device('));
    const keyCodes = { hidCodeMapHtmlCode:hid => hid === 4 ? 'KeyA' : undefined };
    const api = Function('v', 'window', 'localStorage', 'CustomEvent', 'xe', 'performance', 'ue', `
        const x98LightingRequests=new WeakMap(),x98SnapshotRequests=new WeakMap(),x98RestoreRequests=new WeakMap();
        ${source}
        return { trackX98Reset, notifyX98Profile, syncX98SlotLighting, rememberX98SlotLighting, readX98SlotLighting, requestX98Lighting, processX98Lighting, applyX98LightEffect };
    `)(app, window, localStorage, CustomEvent, { error:message => errors.push(message) }, { now:()=>now }, keyCodes);
    const driver = {
        dj:device, prevLight:effect,
        async getLight() { this.prevLight = actual; device.light.lightType = actual.type; },
        async ___checkChanges(_, __, update) { await update(); },
        dev:{
            FEA_CMD_GET_USERPIC:8,
            commonMsg:async () => new Uint8Array(64),
            getCurrentProfile:async () => physicalSlot,
            getLightSetting:async () => ({ ...actual }),
            async getLightPic() {
                for (let packet = 0; packet < 6; packet++) await this.commonMsg([8]);
                return picture;
            },
            setLightPic:async values => { writes++; picture = values; return true; },
            setLightSetting:async value => { writes++; if (rejected) return false; actual = value; return true; }
        }
    };
    async function switchTo(index) {
        physicalSlot = device.KB改键设置.当前按键层 = index;
        api.notifyX98Profile(device, index);
        now += 200;
        await api.syncX98SlotLighting(driver);
    }
    async function setLighting(index, lighting) {
        const result = api.requestX98Lighting(device, index, lighting);
        await api.processX98Lighting(driver);
        return result;
    }

    await switchTo(0);
    assert.ok(api.readX98SlotLighting().every(slot => slot.picture[0].rgb === 0xff0000));
    const writesBeforeRefresh = writes;
    picture = color(0x09c389);
    const refreshed = await setLighting(0);
    assert.deepEqual(refreshed.picture, color(0x09c389));
    assert.deepEqual(api.readX98SlotLighting()[0].picture, color(0xff0000));
    assert.equal(writes, writesBeforeRefresh);
    device.KB改键设置.当前按键层 = 1;
    api.notifyX98Profile(device, 1);
    assert.equal(await api.syncX98SlotLighting(driver), true, 'delay background RGB writes during a slot transition');
    now += 200;
    await api.syncX98SlotLighting(driver);
    assert.equal(errors.length, 0, 'an interrupted background restore is not a write error');
    assert.equal(writes, writesBeforeRefresh);
    physicalSlot = 1;
    await api.syncX98SlotLighting(driver);
    picture = color(0x0000ff);
    await api.rememberX98SlotLighting(driver, 1);
    await switchTo(0);
    assert.deepEqual(picture, color(0xff0000));
    await switchTo(1);
    assert.deepEqual(picture, color(0x0000ff));

    const off = { ...effect, type:'LightOff' };
    physicalSlot = 0;
    await assert.rejects(setLighting(1, off), /slot ativo mudou/);
    await assert.rejects(setLighting(1), /slot ativo mudou/);
    physicalSlot = 1;
    rejected = true;
    await assert.rejects(setLighting(1, off), /recusou/);
    assert.deepEqual(api.readX98SlotLighting()[1].picture, color(0x0000ff));
    rejected = false;
    const draft={亮度_value:4,速度_value:2,color_value:0,color_type:"单色",option_value:0};
    window.x98Preview={transport:"snapshot-only"};
    await assert.rejects(api.applyX98LightEffect(device,"LightOff",draft), /indisponível/);
    assert.equal(await api.processX98Lighting(driver),false);
    delete window.x98Preview;
    const applyOff=api.applyX98LightEffect(device,"LightOff",draft);
    await api.processX98Lighting(driver);
    assert.equal(await applyOff,true);
    await switchTo(0);
    assert.equal(device.light.lightType, effect.type);
    await switchTo(1);
    assert.equal(device.light.lightType, 'LightOff');
    picture=color(0x0000ff);
    const applyCustom=api.applyX98LightEffect(device,"LightUserPicture",draft);
    await api.processX98Lighting(driver);
    assert.equal(await applyCustom,true);
    assert.deepEqual(api.readX98SlotLighting()[1].picture,color(0x0000ff));
    device.light.data={LightUserPicture:{...draft,亮度_value:0,亮度_max:4}};
    const setStudioLayer=async (option, colors, bright)=>{
        const result=api.requestX98Lighting(device,1,undefined,{option,colors:new Map(colors),bright});
        await api.processX98Lighting(driver);
        return result;
    };
    const layer=await setStudioLayer(2,[['KeyA',0x22aa44]]);
    assert.equal(layer.type,'LightUserPicture');
    assert.equal(layer.option,2,'activate the exact layer that was written');
    assert.equal(layer.bright,4,'make the new layer visible when its previous brightness was zero');
    assert.deepEqual(layer.picture,color(0x22aa44));
    assert.deepEqual(api.readX98SlotLighting()[1],layer);
    const dimmed=await setStudioLayer(2,[['KeyA',0x22aa44]],2);
    assert.equal(dimmed.bright,2);
    assert.deepEqual(dimmed.picture,layer.picture,'dimming keeps the original per-key colors');
    const dark=await setStudioLayer(2,[['KeyA',0x22aa44]],0);
    assert.equal(dark.bright,0,'a deliberately selected zero stays off');
    assert.deepEqual(api.readX98SlotLighting()[1],dark);
    const beforeInvalid=writes;
    await assert.rejects(setStudioLayer(2,[['KeyA',0x22aa44]],5),/intensidade/);
    await assert.rejects(setStudioLayer(2,[['KeyA',0x22aa44],['Fn',1]]),/não correspondem/);
    assert.equal(writes,beforeInvalid,'invalid painted keys must fail before USB writes');
    const setPic=driver.dev.setLightPic;
    driver.dev.setLightPic=async()=>true;
    await assert.rejects(setStudioLayer(2,[['KeyA',0x445566]]),/diferem/);
    assert.deepEqual(api.readX98SlotLighting()[1],dark,'save locally only after readback matches');
    driver.dev.setLightPic=setPic;
    device.deviceType.lightLayout.types.push({type:'LightWave'});
    const nativeEffect=api.applyX98LightEffect(device,"LightWave",{...draft,亮度_value:4,速度_value:4});
    await api.processX98Lighting(driver);
    assert.equal(await nativeEffect,true);
    assert.equal(actual.type,'LightWave');
    assert.equal(actual.speed,4);
    assert.equal(actual.bright,4);
    assert.deepEqual(picture,layer.picture,'applying a native effect keeps the saved painting');
    device.deviceType.lightLayout.types.push({type:'LightRipple'});
    const ripple=api.applyX98LightEffect(device,"LightRipple",{...draft,速度_value:1});
    await api.processX98Lighting(driver);
    assert.equal(await ripple,true);
    assert.equal(actual.type,'LightRipple','switching native effects sends the newly selected effect');
    assert.equal(actual.speed,1);
    assert.equal(errors.length, 0);
    window.dispatchEvent(new CustomEvent('attackshark-x98he-reset', { detail:device }));
    assert.deepEqual(api.readX98SlotLighting(), [null, null, null, null]);
    device.deviceType.version={usb:1280};
    const reset=async(sent,ok)=>{
        driver.dev.reset=async flag=>{assert.equal(flag,sent);return ok};
        await api.trackX98Reset(driver,sent);
        window.dispatchEvent(new CustomEvent('attackshark-x98he-reset',{detail:device}));
        await switchTo(0);
    };
    const key="x98-factory-light-2964";
    await reset(false,true);
    await reset(true,false);
    assert.equal(storage.has(key),false);
    actual={type:'LightWave',bright:4,speed:2,rgb:0xffffff,dazzle:true,option:0};
    await reset(true,true);
    assert.equal(JSON.parse(storage.get(key)).firmware,1280);
    assert.deepEqual(JSON.parse(storage.get(key)).lighting,actual);
    storage.set('attackshark-x98he-slot-lighting-v1',JSON.stringify([effect,null,null,null]));
    await setLighting(0,off);
    assert.deepEqual(api.readX98SlotLighting().slice(1),[null,null,null]);
}

async function verifyPublishedLighting() {
    const source = installer.slice(installer.indexOf('async function publishX98Profile('), installer.indexOf('function startX98Shell('));
    let uploaded;
    const device = { id:2964, company:'AttackShark', displayName:'X98 HE', name:'X98 HE' };
    const app = { currentUser:{}, getCurrentDevice:() => ({ deviceType:device }), getCurrentCompany:() => device.company };
    const transport = {
        idToWidthAndHeight:() => ({ width:100, height:50 }),
        shareBitImage:async (...args) => { uploaded = JSON.parse(args.at(-1)); return { errCode:0 }; }
    };
    const publish = Function('v', 'At', 'b_', 'Sr', 'w0', 'Xi', `${source};return publishX98Profile`)(
        app, transport, { encodeAndCompressConfig:JSON.stringify }, device.company, type => type, { config:'config' }
    );
    const lighting = { type:'LightUserPicture', picture:[{ hid:4, index:0, rgb:0xff0000 }] };
    await publish({ name:'Perfil com RGB', lighting, fnLayers:[{fnSys:'win',profile:0,configs:[]}] });
    assert.deepEqual(uploaded.lighting, lighting);
    assert.equal(uploaded.fnLayers, undefined);
    await publish({ name:'Perfil antigo' });
    assert.equal(uploaded.lighting, undefined);
}

async function verifyColorFills() {
    const module = fs.readFileSync(path.join(__dirname, '..', 'perfis.mjs'), 'utf8');
    const source = module.slice(module.indexOf('const previewGeometry ='), module.indexOf('const effectPreviews ='))
        .replaceAll('export function','function');
    const {fill,layout} = Function(source + ';return {fill:x98MakeColorFill,layout:x98KeyLayout}')();
    assert.equal(layout().length,102);
    assert.equal(new Set(layout().map(([key])=>key)).size,102);
    const keys = { KeyA:{keyColor:0}, KeyS:{keyColor:0}, KeyD:{keyColor:0}, F12:{keyColor:0x221100} };
    const horizontal = fill(['KeyD','KeyA','KeyS'],0x000000,0xffffff,'horizontal');
    assert.deepEqual([...horizontal], [['KeyA',0],['KeyS',0x808080],['KeyD',0xffffff]]);
    assert.deepEqual([...fill(['KeyA','F1'],0xff0000,0x112233,'vertical')], [['F1',0xff0000],['KeyA',0x112233]]);
    assert.deepEqual([...fill(['KeyA','KeyS','KeyD'],1,2,'alternating')], [['KeyA',1],['KeyS',2],['KeyD',1]]);
    assert.deepEqual([...fill(['KeyA','KeyS'],0x001100,0xffffff,'vertical')], [['KeyA',0x001100],['KeyS',0x001100]]);
    const editor = {totalFrames:[{}],currentIndex:0,penColor:0x003322,addUndoList(){},
        syncKeyboardColorsToCurrentFrame(){}};
    await paint({codes:['KeyA','KeyS','KeyD'],keys,editor,isCurrent:()=>true,fill:horizontal});
    assert.equal(keys.KeyA.keyColor,0);
    assert.equal(keys.KeyS.keyColor,0x808080);
    assert.equal(keys.KeyD.keyColor,0xffffff);
    assert.equal(keys.F12.keyColor,0x221100);
}

function verifyLightingControls() {
    const start = installer.indexOf('function ProfileX98LightParameters(');
    const end = installer.indexOf('function mountX98Picker(', start);
    const node = (type, props) => ({type, props});
    const picker = Symbol('picker');
    const render = Function('h', 'd', 'v', 'X98Picker',
        installer.slice(start, end) + ';return ProfileX98LightParameters')(
        {useReducer:() => [0, () => {}], useId:() => 'light'},
        {jsx:node, jsxs:node}, {languageCode:'pt'}, picker
    );
    const data = {亮度_max:4, 亮度_value:2, 速度_max:0, 速度_value:0, option_value:0, option_arr:['Padrão 1', '', 'Padrão 3']};
    const [brightness, speed, variation] = render({data, labels:{}, disabled:false}).props.children;
    const range = brightness.props.children[1].props;
    assert.equal(range.id, 'light-bright');
    assert.equal(brightness.props.children[0].props.children[0].props.htmlFor, range.id);
    range.onChange({currentTarget:{value:'3'}});
    assert.equal(data.亮度_value, 3);
    assert.equal(speed.props.children[1].props.disabled, true);
    const control = variation.props.children[1];
    assert.equal(control.type, picker);
    assert.deepEqual(control.props.items.map(item => item.value), [0, 2]);
    control.props.onSelect(2);
    assert.equal(data.option_value, 2);
    assert.equal(render({data, labels:{}, disabled:true}).props.children[2].props.children[1].props.disabled, true);
}

(async () => {
    assert.deepEqual(Array.from(presets, item => item.name),
        ['CS2', 'LoL', 'Valorant', 'Rainbow Six Siege', 'Apex Legends', 'Dota 2']);
    for (const { name, keys: codes } of presets) {
        assert.equal(new Set(codes).size, codes.length, name);
        const keys = Object.fromEntries(['F12', ...codes].map(code => [code, { keyColor: 0 }]));
        const actions = [];
        const editor = {
            penColor: 0xffd634,
            totalFrames: [],
            currentIndex: 0,
            addUndoList() { actions.push('undo'); },
            addFrame() { actions.push('frame'); this.totalFrames.push({}); },
            syncKeyboardColorsToCurrentFrame() { actions.push('preview'); }
        };
        assert.equal(await paint({ codes, keys, editor, isCurrent: () => true }), true);
        assert.deepEqual(actions, ['undo', 'frame', 'preview']);
        assert.ok(codes.every(code => keys[code].keyColor === 0xffd634), name);
        assert.equal(keys.F12.keyColor, 0, name);

        keys[codes[0]].keyColor = 0;
        actions.length = 0;
        assert.equal(await paint({ codes, keys, editor, isCurrent: () => false }), false);
        assert.deepEqual(actions, ['undo']);
        assert.equal(keys[codes[0]].keyColor, 0);
    }
    await verifyPresetReplacement();
    await verifySlotLighting();
    await verifyPublishedLighting();
    await verifyColorFills();
    verifyLightingControls();
    console.log('PASS game presets, separate slot lighting, per-key restoration, reset, publication payload and lighting controls');
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
