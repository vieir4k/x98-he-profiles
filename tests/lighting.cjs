
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const installer = fs.readFileSync(path.join(__dirname, '..', 'Instalar-Perfis.ps1'), 'utf8');
const start = installer.indexOf('const x98LightGroups={');
const end = installer.indexOf('function ProfileX98LightTargets(){', start);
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
    console.log('PASS game preset replacement, per-frame colors, manual paint, undo/redo, and stale device guard');
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
