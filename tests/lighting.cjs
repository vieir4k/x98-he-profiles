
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

(async () => {
    assert.deepEqual(Array.from(presets, item => item.name),
        ['CS2', 'LoL', 'VALORANT', 'Rainbow Six Siege', 'Apex Legends', 'Dota 2']);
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
    console.log('PASS six game presets, palette color, undo, preview only, and stale device guard');
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
