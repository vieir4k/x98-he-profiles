import { mountX98Picker, perfilState as app, perfilRecords as records, perfilPaths as paths, decodeProfileX98Record, openX98KeyTest, publishX98Profile, requestX98Lighting, requestX98Snapshot, requestX98Restore, selectX98Slot, x98KeyLabel, bindX98Backdrop } from "./index.b078bf5f.js";

const deviceId = 2964;
const maxFileSize = 8 * 1024 * 1024;
const storageKey = "DeviceTest_02_2964";
const aliasesKey = "attackshark-x98he-slot-names";
const slotsKey = "attackshark-x98he-profiles-v3";
const catalogKey = "attackshark-x98he-library-v1";
const recoveryKey = "attackshark-x98he-recovery-v1";
const catalogFormat = "attack-shark-x98-he-catalog";
const format = "attack-shark-x98-he-profile";
const libraryFormat = "attack-shark-x98-he-library";
const keyboard = () => app.getCurrentDevice?.();
const isX98 = () => Number(keyboard()?.deviceType?.id) === deviceId && keyboard()?.deviceType?.type === "keyboard";
const slot = () => Number(keyboard()?.KB改键设置?.当前按键层 ?? 0);
const usbHistory = [];
let lastUsbSlot = null;
const usbText = {
    read:"Leitura do slot", identify:"Confirmar slot", mapping:"Mapeamentos", magnetic:"Ajustes magnéticos",
    rgb:"Iluminação", rate:"Taxa de atualização", write:"Gravação e conferência", local:"Cópia no PC", activate:"Troca de slot"
};
const usbResults = {pending:"Em andamento", ok:"Confirmado", failed:"Falhou", unknown:"Resultado incerto"};

function recordUsb(slotNumber,phase,result,elapsed) {
    usbHistory.unshift({slot:slotNumber+1,phase:usbText[phase],result:usbResults[result],elapsed:Math.round(elapsed)});
    if (usbHistory.length > 24) usbHistory.pop();
}

async function usbStep(index,phase,action) {
    const started = performance.now();
    try {
        const result = await action();
        recordUsb(index,phase,"ok",performance.now()-started);
        return result;
    } catch (error) {
        const result = error.outcomeUnknown ? "unknown" : "failed";
        recordUsb(index,phase,result,performance.now()-started);
        throw error;
    }
}

function object(value) {
    return value !== null && typeof value === "object" && !Array.isArray(value);
}

function arrayOfRecords(value, max) {
    return Array.isArray(value) && value.length <= max && value.every(object);
}

function profileName(value) {
    const name = typeof value === "string" ? value.trim() : "";
    if (!name || name.length > 64 || /[\u0000-\u001f\u007f]/u.test(name)) {
        throw new Error("Use um nome de perfil com 1 a 64 caracteres.");
    }
    return name;
}

function readAliases() {
    try {
        const names = JSON.parse(localStorage.getItem(aliasesKey) || "{}");
        return object(names) ? names : {};
    } catch {
        return {};
    }
}

function currentSnapshot() {
    return JSON.parse(localStorage.getItem(storageKey) || "{}");
}

function safeLighting(value) {
    if (value == null) return undefined;
    if (!object(value) || typeof value.type !== "string" || !/^Light[A-Za-z0-9]+$/.test(value.type) ||
        typeof value.dazzle !== "boolean") {
        throw new Error("O efeito RGB do arquivo não pode ser restaurado por este painel.");
    }
    const { type, bright, speed, rgb, dazzle, option } = value;
    for (const [number, max] of [[bright, 15], [speed, 15], [rgb, 0xffffff], [option, 15]]) {
        if (!Number.isInteger(number) || number < 0 || number > max) {
            throw new Error("O arquivo contém parâmetros RGB inválidos.");
        }
    }
    let picture;
    if (type === "LightUserPicture") {
        if (option >= 5 || !arrayOfRecords(value.picture, 128) || !value.picture.length) {
            throw new Error("A pintura RGB não está completa.");
        }
        const seen = new Set();
        picture = value.picture.map(({ hid, index, rgb }) => {
            const key = `${hid}:${index}`;
            if (!Number.isInteger(hid) || hid === 0 || hid < -0x80000000 || hid > 0xffffffff ||
                !Number.isInteger(index) || index < 0 || index >= 128 ||
                !Number.isInteger(rgb) || rgb < 0 || rgb > 0xffffff || seen.has(key)) {
                throw new Error("A pintura RGB contém uma tecla ou cor inválida.");
            }
            seen.add(key);
            return { hid, index, rgb };
        }).sort((a, b) => a.hid - b.hid || a.index - b.index);
    }
    return { type, bright, speed, rgb, dazzle, option, picture };
}

function safeProfile(data, name) {
    if (!object(data) || Number(data.deviceType?.id) !== deviceId ||
        (data.fn != null && typeof data.fn !== "boolean")) {
        throw new Error("Este arquivo não corresponde ao Attack Shark X98 HE.");
    }
    const mappings = data.value ?? [];
    const layers = data.configValuesForAllSonProfiles ?? [];
    const magnetic = data.magnetismModes ?? [];
    if (!arrayOfRecords(mappings, 256) || !arrayOfRecords(magnetic, 256) ||
        !Array.isArray(layers) || layers.length > 8 || !layers.every(layer => arrayOfRecords(layer, 256)) ||
        ![mappings.length, magnetic.length, ...layers.map(layer => layer.length)].some(Boolean)) {
        throw new Error("O arquivo não contém uma configuração de teclado válida.");
    }
    let reportRate;
    if (data.reportRate != null) {
        reportRate = Number(data.reportRate);
        if (!Number.isInteger(reportRate) || reportRate < 0 || reportRate > 8000) {
            throw new Error("A taxa de consulta do perfil está fora do intervalo esperado.");
        }
    }
    return {
        deviceType: { id: deviceId },
        name: profileName(name ?? data.name),
        fn: data.fn === true,
        reportRate,
        value: mappings,
        configValuesForAllSonProfiles: layers,
        magnetismModes: magnetic,
        lighting: safeLighting(data.lighting)
    };
}

function slotData(snapshot, index, name) {
    if (!object(snapshot) || !arrayOfRecords(snapshot.configs, 32) ||
        !arrayOfRecords(snapshot.磁轴, 8) || !arrayOfRecords(snapshot.fnConfigs, 16) ||
        !arrayOfRecords(snapshot.configs.find(group => group.profile === index && group.sonProfile === 0)?.configs ?? [], 256)) {
        throw new Error("Os dados do teclado estão incompletos. Para criar um backup, use Ler do teclado e tente de novo.");
    }
    // The X98 driver stores a 128-entry magnetic table alongside the 102-key maps.
    if (snapshot.磁轴.some(group => !arrayOfRecords(group.modes, 128)) ||
        snapshot.configs.some(group => !arrayOfRecords(group.configs, 102)) ||
        snapshot.fnConfigs.some(group => !arrayOfRecords(group.configs, 102))) {
        throw new Error("Os registros de teclas ou ajustes magnéticos estão em um formato incompatível com o X98 HE.");
    }
    const configs = snapshot.configs.filter(group => group.profile === index);
    return safeProfile({
        deviceType: { id: deviceId },
        name,
        value: configs.find(group => group.sonProfile === 0)?.configs ?? [],
        configValuesForAllSonProfiles: Array.from({length:4}, (_, layer) => configs.find(group => group.sonProfile === layer)?.configs ?? []),
        magnetismModes: snapshot.磁轴.find(group => group.profile === index)?.modes ?? []
    });
}

function importData(json, name, index) {
    if (json?.format === format) {
        if (json.version !== 1 && json.version !== 2) throw new Error("Versão do arquivo de perfil incompatível.");
        return safeProfile(json.profile, name || undefined);
    }
    if (object(json) && Array.isArray(json.configs) && Array.isArray(json.磁轴)) {
        return slotData(json, index, name || `Perfil ${index + 1}`);
    }
    throw new Error("Selecione um perfil exportado por este painel ou o backup JSON antigo.");
}

const indexes = [0, 1, 2, 3];
const defaultName = index => "Perfil " + (index + 1);
const emptySlots = () => indexes.map(() => ({ name: "", profile: null }));

function removeSlotBackup(slots, index) {
    const moved = slots.slice(index + 1).map(item => item.profile ? { ...item, needsRestore: true } : item);
    return [...slots.slice(0, index), ...moved, { name: "", profile: null }];
}

function profileFilename(name, index) {
    let base = name.replace(/[<>:"/\\|?*\u0000-\u001f\u007f]/gu, "-").trim().replace(/[. ]+$/u, "");
    if (!base) base = defaultName(index);
    if (/^(?:CON|PRN|AUX|NUL|COM[0-9¹²³]|LPT[0-9¹²³])(?:\.|$)/iu.test(base)) base = "_" + base;
    return base + ".json";
}

function normalizeSlots(list) {
    if (!Array.isArray(list) || list.length !== 4) throw new Error("O arquivo precisa ter quatro slots.");
    return list.map(item => {
        if (!object(item)) throw new Error("O arquivo contém um slot inválido.");
        const name = item.name ? profileName(item.name) : "";
        const profile = item.profile ? safeProfile(item.profile, name || undefined) : null;
        if (profile?.fn) throw new Error("Use um perfil de teclado, sem backup exclusivo da camada Fn.");
        return { name: name || profile?.name || "", profile, needsRestore: Boolean(profile && item.needsRestore) };
    });
}

function catalogProfile(value) {
    const profile = safeProfile(value);
    if (profile.fn) throw new Error("Selecione um perfil de teclado.");
    return profile;
}

function readCatalog() {
    const records = JSON.parse(localStorage.getItem(catalogKey) || "[]");
    if (!Array.isArray(records)) throw new Error("Não foi possível ler a biblioteca local.");
    return records.map(({ id, profile }) => ({ id, profile: catalogProfile(profile) }));
}

function addToCatalog(catalog, profiles) {
    const known = new Set(catalog.map(item => JSON.stringify(item.profile)));
    const updated = [...catalog];
    for (const source of profiles) {
        const profile = catalogProfile(source);
        const key = JSON.stringify(profile);
        if (known.has(key)) continue;
        known.add(key);
        updated.push({ id: crypto.randomUUID(), profile });
    }
    return updated;
}

function mergeLegacy(profiles, aliases = {}) {
    const slots = emptySlots();
    const remaining = [];
    for (const profile of profiles) {
        const match = /^Perfil ([1-4])\b/i.exec(profile.name);
        const named = indexes.find(index => aliases[index] === profile.name);
        const index = named ?? (match ? Number(match[1]) - 1 : undefined);
        if (index !== undefined && !slots[index].profile) slots[index].profile = profile;
        else remaining.push(profile);
    }
    for (const index of indexes) {
        const entry = slots[index];
        entry.profile ??= remaining.shift() ?? null;
        entry.name = aliases[index] || entry.profile?.name || "";
    }
    return normalizeSlots(slots);
}

let migration;
async function readSlots() {
    const saved = localStorage.getItem(slotsKey);
    if (saved !== null) {
        const raw = JSON.parse(saved);
        const slots = normalizeSlots(raw);
        const kept = slots.flatMap((item, index) => item.profile || !raw[index].clearedAt ? [
            item.profile && raw.slice(0, index).some(previous => previous.clearedAt && !previous.profile)
                ? { ...item, needsRestore: true } : item
        ] : []);
        if (kept.length === slots.length) return slots;
        const compacted = [...kept, ...emptySlots().slice(kept.length)];
        writeSlots(compacted);
        return compacted;
    }
    migration ??= migrateSlots().finally(() => { migration = undefined; });
    return migration;
}

async function migrateSlots() {
    const pathsToRead = paths.DBPATH;
    let timeout;
    try {
        const items = await Promise.race([
            records.getAllItems(pathsToRead.CONFIG_NEW, pathsToRead.CONFIG_NEW_BUFFER),
            new Promise((_, reject) => {
                timeout = setTimeout(() => reject(new Error("O driver demorou para ler os perfis. Reabra esta tela para tentar novamente.")), 8000);
            })
        ]);
        const profiles = [];
        for (const item of items.sort((a, b) => b.create_at - a.create_at)) {
            if (item.screen_type !== "config") continue;
            try {
                const profile = decodeProfileX98Record(item.data);
                if (Number(profile?.deviceType?.id) === deviceId && profile.fn !== true) profiles.push(safeProfile(profile));
            } catch (error) {
                console.warn("Registro anterior preservado no banco do driver.", item.id, error);
            }
        }
        const slots = mergeLegacy(profiles, readAliases());
        if (items.length) {
            const catalog = addToCatalog(readCatalog(), profiles);
            localStorage.setItem(catalogKey, JSON.stringify(catalog));
            writeSlots(slots);
        }
        return slots;
    } finally {
        clearTimeout(timeout);
    }
}

function writeSlots(slots) {
    localStorage.setItem(slotsKey, JSON.stringify(slots));
    window.dispatchEvent(new Event("attackshark-x98he-alias-change"));
}

function download(data, name) {
    const url = URL.createObjectURL(new Blob([JSON.stringify(data, null, 2)], { type: "application/json" }));
    const anchor = document.createElement("a");
    anchor.href = url;
    anchor.download = name;
    anchor.click();
    setTimeout(() => URL.revokeObjectURL(url), 60000);
}

const profileEvent = "attackshark-x98he-profile-confirmed";
const profileFailureEvent = "attackshark-x98he-profile-failed";

function describeBackup(profile) {
    const layers = [profile.value, ...profile.configValuesForAllSonProfiles.slice(1, 4)];
    const mappings = layers.reduce((count, layer) => count + layer.length, 0);
    return [
        mappings ? `Teclas · ${mappings} registros de configuração` : "Teclas · sem registros de mapeamento",
        profile.magnetismModes.length ? "Ajustes magnéticos · incluídos" : "Ajustes magnéticos · ausentes",
        !profile.lighting ? "RGB · ausente" :
            profile.lighting.type === "LightOff" ? "RGB · desligado no backup" :
                profile.lighting.picture ? "RGB · cores por tecla incluídas" : "RGB · efeito ativo incluído"
    ];
}

const magneticFields = {
    travel:"Acionamento", liftTravel:"Soltura", deadZoneTravel:"Zona morta", topDeadZoneTravel:"Zona morta superior",
    fire:"Rapid Trigger", firePressTravel:"RT pressão", fireLiftTravel:"RT soltura",
    option:"Modo", 轴体:"Switch", snapKey:"Snap Key"
};

function canonical(value) {
    if (Array.isArray(value)) return value.map(canonical);
    if (!object(value)) return value;
    return Object.fromEntries(Object.keys(value).sort().map(key => [key,canonical(value[key])]));
}

const sameValue = (left,right) => JSON.stringify(canonical(left)) === JSON.stringify(canonical(right));
const keyIdentity = item => item.original ?? item.hid ?? item.id;
const keyIndex = item => item.index ?? 0;
function keyed(records) {
    const entries = new Map();
    for (const item of records) {
        const identity = keyIdentity(item);
        if (typeof identity !== "string" && !Number.isFinite(identity)) throw new Error("Um registro do perfil não identifica a tecla.");
        const key = JSON.stringify([identity,keyIndex(item)]);
        if (entries.has(key)) throw new Error("O perfil tem registros duplicados para a mesma tecla.");
        entries.set(key,item);
    }
    return entries;
}

function changesIn(before, after, partial = false) {
    const left = keyed(before), right = keyed(after);
    const keys = partial ? right.keys() : new Set([...left.keys(),...right.keys()]);
    return [...keys].flatMap(key => {
        const current = left.get(key), next = right.get(key);
        return sameValue(current,next) ? [] : [{current,next}];
    });
}

function compareProfiles(before, after) {
    const layers = profile => [profile.value,...profile.configValuesForAllSonProfiles.slice(1,4)];
    const currentLayers = layers(before);
    const mapping = layers(after).flatMap((items,i)=>changesIn(currentLayers[i]??[],items).map(change=>({...change,layer:i})));
    const magnetic = changesIn(before.magnetismModes,after.magnetismModes,true);
    const rgb = !after.lighting ? "O backup não inclui RGB. A iluminação do teclado será preservada." :
        !before.lighting ? "A leitura do RGB atual ficou indisponível. A cópia de recuperação ficará sem RGB." :
        sameValue(before.lighting,after.lighting) ? "RGB sem diferenças." :
        after.lighting.type === "LightOff" ? "O backup desliga a iluminação." : "O backup altera o efeito ou as cores.";
    return {mapping,magnetic,rgb,rateChanged:Boolean(after.reportRate && before.reportRate !== after.reportRate)};
}

function readRecovery() {
    const list = JSON.parse(localStorage.getItem(recoveryKey) || "[]");
    if (!Array.isArray(list)) throw new Error("Não foi possível ler o histórico de recuperação.");
    return list.filter(item => object(item) && typeof item.id === "string" && Number.isInteger(item.index) &&
        item.index >= 0 && item.index < 4 && Number.isFinite(item.at))
        .map(item=>({...item,profile:catalogProfile(item.profile)}));
}

function keepRecovery(list,index,profile) {
    const latest = list.find(item=>item.index===index);
    if (latest && sameValue(latest.profile,profile)) return list;
    const copy = {id:crypto.randomUUID(),index,profile,at:Date.now()};
    const older = new Set(list.filter(item=>item.index===index).slice(2).map(item=>item.id));
    return [copy,...list.filter(item=>!older.has(item.id))];
}

function displayValue(value) {
    if (value == null) return "—";
    if (typeof value === "boolean") return value ? "Ligado" : "Desligado";
    if (typeof value === "number") return String(value);
    return typeof value === "string" ? value : JSON.stringify(canonical(value));
}

function mappingLabel(item) {
    if (!item) return "Padrão da camada";
    const value = item.value ?? item.key ?? item.keys ?? item.config;
    return [item.type, value == null ? "" : displayValue(value)].filter(Boolean).join(" · ") || "Configuração personalizada";
}

export function activateSlot(index, active) {
    const device = keyboard();
    if (!isX98() || !device?.isOnline) throw new Error("Conecte o X98 HE para trocar de slot.");
    if (index === active && index === slot()) return Promise.resolve();
    return new Promise((resolve, reject) => {
        const finish = error => {
            clearTimeout(timer);
            window.removeEventListener(profileEvent, changed);
            window.removeEventListener(profileFailureEvent, failed);
            if (error) reject(new Error(error));
            else resolve();
        };
        const changed = ({ detail }) => {
            if (detail.device === device && detail.index === index) finish();
        };
        const failed = ({ detail }) => {
            if (detail.device === device && detail.index === index) finish(detail.message);
        };
        const timer = setTimeout(() => finish("O app não recebeu a confirmação da troca. Confira o slot ativo antes de tentar novamente."), 12000);
        window.addEventListener(profileEvent, changed);
        window.addEventListener(profileFailureEvent, failed);
        if (!selectX98Slot(index)) finish("O slot não está disponível.");
    });
}

const slotIcons = {
    compare: "M8 5h12m-4-4 4 4-4 4M16 19H4m4-4-4 4 4 4",
    import: "M12 16V4m-5 5 5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4",
    export: "M12 4v12m-5-5 5 5 5-5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4",
    rename: "m14 6 4 4M4 20l4-.8L20 7.2 16.8 4 4.8 16 4 20Z",
    save: "M5 4h12l3 3v13H4V4h1Zm2 0v6h9V4M7 20v-6h10v6",
    restore: "M3 8h18v12H3zM8 12h.01M12 12h.01M16 12h.01M8 16h8m-4-8V3",
    publish: "M8.6 10.5 15.4 6.5m-6.8 7 6.8 4M9 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm12-7a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm0 14a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z",
    remove: "M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5",
    confirm: "m5 12 4 4L19 6",
    cancel: "m6 6 12 12M18 6 6 18"
};

export function mountProfiles(host, target) {
    const panel = document.createElement("div");
    panel.className = "attackshark-slots";
    panel.innerHTML = `
        <header>
            <div><h1>Perfis do teclado</h1><p>Selecione um slot e salve via USB. O app mantém uma cópia do perfil gravado.</p></div>
            <div class="slot-actions">
                <button type="button" data-slot="button" data-variant="outline" data-community aria-expanded="false" aria-controls="x98-community-downloads"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 17a5 5 0 0 1 .6-9.7 7 7 0 0 1 13 2.4 4 4 0 0 1 .4 7.6M12 11v10m-4-4 4 4 4-4"/></svg>Importar da Comunidade</button>
                <button type="button" data-slot="button" data-variant="outline" data-key-test>Testar teclas</button>
                <button type="button" data-slot="button" data-variant="outline" data-diagnostics>Diagnóstico USB</button>
                <button type="button" data-slot="button" data-variant="outline" data-all>Backups <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg></button>
                <div class="x98-files-menu" id="x98-backups" hidden>
                    <button type="button" data-capture>Copiar slot ativo para o PC</button>
                    <button type="button" data-import>Importar os 4 slots</button>
                    <button type="button" data-export>Exportar os 4 slots</button>
                    <button type="button" data-catalog-export hidden>Exportar perfis arquivados</button>
                    <button type="button" data-recover>Histórico de recuperação</button>
                </div>
            </div>
        </header>
        <form id="x98-community-downloads" class="slot-community" hidden>
            <p>Escolha uma cópia baixada neste PC e o slot de destino. Para gerenciar publicações online, acesse <strong>Comunidade → Configurações do teclado → Meus compartilhamentos</strong>.</p>
            <div class="slot-actions">
                <div class="x98-download-field"><span>Perfil baixado neste PC</span><div data-download></div></div>
                <button type="button" class="x98-delete-download" data-remove-download aria-label="Excluir download" data-x98-tip="Excluir esta cópia do PC. Os slots e a publicação online são preservados."><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6h18M9 6V3h6v3m-10 0 1 15h12l1-15M10 10v7m4-7v7"/></svg></button>
                <div class="x98-download-field"><span>Slot de destino</span><div data-destination></div></div>
                <button type="submit" data-slot="button" data-variant="default">Copiar para o slot</button>
                <button type="button" data-slot="button" data-variant="outline" data-community-close>Fechar</button>
            </div>
        </form>
        <table><thead><tr><th scope="col">Slot</th><th scope="col">Perfil</th><th scope="col">Cópia no PC</th><th scope="col">Ações</th></tr></thead><tbody></tbody></table>
        <dialog data-slot="alert-dialog-content" class="slot-confirm" role="alertdialog" aria-labelledby="x98-confirm-title" aria-describedby="x98-confirm-message">
            <h2 id="x98-confirm-title"></h2><p id="x98-confirm-message"></p><ul hidden></ul>
            <section class="x98-comparison" hidden></section>
            <div class="slot-actions"><button type="button" data-slot="button" data-variant="outline" data-cancel autofocus>Cancelar</button><button type="button" data-slot="button" data-variant="default" data-continue>Confirmar</button></div>
        </dialog>
        <dialog data-slot="alert-dialog-content" class="slot-confirm x98-profile-tool" data-recovery-dialog aria-labelledby="x98-recovery-title">
            <h2 id="x98-recovery-title">Histórico de recuperação</h2>
            <p>Cópias feitas antes de substituir dados no teclado. Escolha uma versão para revisar no slot original.</p>
            <div class="x98-tool-list" data-recovery-list></div>
            <div class="slot-actions"><button type="button" data-slot="button" data-variant="outline" data-close-recovery autofocus>Fechar</button></div>
        </dialog>
        <dialog data-slot="alert-dialog-content" class="slot-confirm x98-profile-tool" data-diagnostic-dialog aria-labelledby="x98-diagnostic-title">
            <h2 id="x98-diagnostic-title">Diagnóstico USB</h2>
            <p data-diagnostic-state role="status"></p>
            <pre class="x98-tool-list" data-diagnostic-report tabindex="0" aria-label="Relatório USB"></pre>
            <div class="slot-actions">
                <button type="button" data-slot="button" data-variant="outline" data-close-diagnostics autofocus>Fechar</button>
                <button type="button" data-slot="button" data-variant="outline" data-copy-diagnostics>Copiar diagnóstico</button>
                <button type="button" data-slot="button" data-variant="default" data-retry-read>Ler slot ativo</button>
            </div>
        </dialog>
        <p role="status" class="slot-status"></p>
        <input type="file" accept=".json,application/json" hidden>
    `;
    host.append(panel);

    const find = selector => panel.querySelector(selector);
    const file = find("input[type=file]");
    const confirmation = find(".slot-confirm");
    const community = find("#x98-community-downloads");
    const communityToggle = find("[data-community]");
    const downloadedProfiles = mountX98Picker(find("[data-download]"));
    const destinations = mountX98Picker(find("[data-destination]"));
    const removeDownload = find("[data-remove-download]");
    let selectedDownload = 0, destination = 0;
    function drawPickers() {
        if (community.hidden) return;
        const disabled = busy || !downloads.length;
        const options = downloads.map(({ profile, date }, value) => {
            const ts = Number(date);
            const day = ts > 0 ? new Date(ts < 1e12 ? ts * 1000 : ts) : null;
            const suffix = day && Number.isFinite(+day) ? " (" + day.toLocaleDateString("pt-BR") + ")" : "";
            return { name: profile.name + suffix, value };
        });
        downloadedProfiles.render({
            kind:"download", title:options.length ? "Perfil baixado" : "Nenhum perfil baixado",
            items:options, current:selectedDownload, disabled,
            onSelect:value => { selectedDownload = value; drawPickers(); }
        });
        destinations.render({
            kind:"destination", title:"Slot de destino", current:destination, disabled,
            items:indexes.map(value => ({ value, name:(value + 1) + " · " + (slots[value].name || defaultName(value)) })),
            onSelect:value => { destination = value; drawPickers(); }
        });
        removeDownload.disabled = disabled;
    }
    let downloads = [];
    let slots = emptySlots();
    let catalog = [];
    let active = keyboard()?.isOnline ? slot() : null;
    let connected = keyboard()?.isOnline;
    let editing = indexes.includes(target) ? target : null;
    let importIndex = null;
    let draft;
    let busy = false;
    let ready = false;
    let stopped = false;
    let answer;

    function status(message, error = false) {
        if (stopped) return;
        const node = find("[role=status]");
        node.textContent = message;
        node.toggleAttribute("data-error", error);
    }

    function button(label, action, disabled, primary = false) {
        const node = document.createElement("button");
        node.type = "button";
        node.dataset.slot = "button";
        node.dataset.variant = primary ? "default" : "outline";
        node.textContent = label;
        node.disabled = disabled;
        node.onclick = action;
        return node;
    }

    function iconButton(key, label, action, disabled, index, primary = false, description = label, showLabel = false) {
        const node = button(label, action, disabled, primary);
        node.classList.add("slot-icon");
        node.dataset.focus = key + index;
        node.setAttribute("aria-label", label + " · Slot " + (index + 1));
        node.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="' + slotIcons[key] + '"></path></svg>';
        if (showLabel) {
            node.classList.add("slot-labeled");
            node.append(label);
        }
        const wrapper = document.createElement("span");
        wrapper.className = "slot-tool";
        node.dataset.x98Tip = description;
        node.setAttribute("aria-description", description);
        wrapper.append(node);
        return wrapper;
    }

    function save(index, item) {
        const previous = slots[index].profile;
        if (previous && previous !== item.profile && JSON.stringify(previous) !== JSON.stringify(item.profile)) {
            saveCatalog(addToCatalog(catalog, [previous]));
        }
        const updated = slots.map((value, position) => position === index ? item : value);
        writeSlots(updated);
        slots = updated;
        draft = undefined;
    }

    function saveCatalog(updated) {
        if (updated.length === catalog.length && updated.every((item, index) => item === catalog[index])) return;
        try { localStorage.setItem(catalogKey, JSON.stringify(updated)); }
        catch { throw new Error("Sem espaço para salvar a biblioteca. Exporte perfis antes de liberar espaço."); }
        catalog = updated;
    }

    function exportOne(profile, index) {
        download({ format, version: profile.lighting ? 2 : 1, profile }, profileFilename(profile.name, index));
    }

    function renderComparison(comparison) {
        const area = find(".x98-comparison");
        area.hidden = !comparison;
        area.replaceChildren();
        if (!comparison) return;
        const summary = document.createElement("p");
        const {mapping,magnetic,rgb,rateChanged} = comparison;
        summary.textContent = `Mapeamento: ${mapping.length} · Ajustes magnéticos: ${magnetic.length}. ${rgb}`;
        area.append(summary);
        if (rateChanged) {
            const rate = document.createElement("p");
            rate.textContent = "O backup também altera a taxa de atualização.";
            area.append(rate);
        }
        for (const [name,records,isMagnetic] of [["Mapeamentos por camada",mapping,false],["Ajustes magnéticos",magnetic,true]]) {
            if (!records.length) continue;
            const list = document.createElement("details");
            const label = document.createElement("summary");
            label.textContent = `${name} (${records.length})`;
            const rows = document.createElement("ul");
            for (const {current,next,layer} of records) {
                const item = document.createElement("li");
                const key = next ?? current;
                const identity = keyIdentity(key);
                const head = `Tecla ${x98KeyLabel(identity)}${keyIndex(key) ? " · posição "+keyIndex(key) : ""}`;
                if (isMagnetic) {
                    const fields = [...new Set([...Object.keys(current??{}),...Object.keys(next??{})])]
                        .filter(field=>!sameValue(current?.[field],next?.[field]));
                    item.textContent = `${head} · ${fields.map(field=>`${magneticFields[field]??field} ${displayValue(current?.[field])} → ${displayValue(next?.[field])}`).join(" · ")}`;
                } else {
                    item.textContent = `${head} · camada ${layer+1} · ${mappingLabel(current)} → ${mappingLabel(next)}`;
                }
                rows.append(item);
            }
            list.append(label,rows);
            area.append(list);
        }
    }

    function ask(message, details = [], confirm = "Confirmar", comparison = null, viewOnly = false) {
        if (stopped) return Promise.resolve(false);
        status("");
        confirmation.querySelector("h2").textContent = confirm;
        confirmation.querySelector("p").textContent = message;
        const summary = confirmation.querySelector("ul");
        summary.replaceChildren(...details.map(detail => {
            const item = document.createElement("li");
            item.textContent = detail;
            return item;
        }));
        summary.hidden = !details.length;
        renderComparison(comparison);
        find("[data-continue]").textContent = confirm;
        find("[data-continue]").hidden = viewOnly;
        find("[data-cancel]").textContent = viewOnly ? "Fechar" : "Cancelar";
        confirmation.showModal();
        find("[data-cancel]").focus();
        return new Promise(resolve => { answer = resolve; });
    }

    function finish(accepted) {
        if (confirmation.open) confirmation.close();
        answer?.(accepted);
        answer = undefined;
    }

    async function run(action, progress = "") {
        if (busy || !ready || stopped) return;
        const focus = panel.contains(document.activeElement) ? document.activeElement.dataset.focus : "";
        busy = true;
        status(progress);
        render();
        try { await action(); }
        catch (error) { status(error.message || "Não foi possível concluir.", true); }
        finally {
            busy = false;
            render();
            if (focus) find('[data-focus="' + focus + '"]')?.focus();
        }
    }

    function closeDownloads(restoreFocus = true) {
        community.hidden = true;
        communityToggle.setAttribute("aria-expanded", "false");
        downloadedProfiles.render({kind:"download", items:[], disabled:true, title:"Perfil baixado"});
        destinations.render({kind:"destination", items:[], disabled:true, title:"Slot de destino"});
        downloads = [];
        if (restoreFocus) communityToggle.focus();
    }

    async function saveImported(index, profile) {
        if (profile.fn) throw new Error("Selecione um perfil do teclado.");
        const previous = slots[index].profile;
        const message = previous
            ? `Copiar “${profile.name}” para o slot ${index + 1} no app? A cópia anterior ficará no arquivo.`
            : `Copiar “${profile.name}” para o slot ${index + 1} no app?`;
        if (!await ask(message, describeBackup(profile), "Copiar para o app")) return false;
        save(index, { name: profile.name, profile, needsRestore: true });
        editing = null;
        status("Backup importado no slot " + (index + 1) + (profile.lighting ? " com RGB." : " sem dados de RGB.") + " Para gravar, use Salvar no teclado" + (active === index ? "." : " após ativar esse slot."));
        return true;
    }

    let opened;
    function dismissMenus() {
        if (!opened) return;
        opened.menu.hidden = true;
        opened.trigger.setAttribute("aria-expanded", "false");
        opened = null;
    }
    function dismissOutside(event) {
        if (opened && !opened.menu.contains(event.target) && !opened.trigger.contains(event.target)) dismissMenus();
    }
    function linkMenu(trigger, menu) {
        menu.hidden = true;
        trigger.setAttribute("aria-expanded", "false");
        trigger.setAttribute("aria-controls", menu.id);
        trigger.onclick = () => {
            const wasOpen = opened?.menu === menu;
            dismissMenus();
            if (wasOpen) return;
            opened = {trigger, menu};
            menu.hidden = false;
            trigger.setAttribute("aria-expanded", "true");
            const box = trigger.getBoundingClientRect();
            const top = box.bottom + 6;
            menu.style.left = Math.max(8, box.right - menu.offsetWidth) + "px";
            menu.style.top = Math.max(8, Math.min(innerHeight - menu.offsetHeight - 8,
                top + menu.offsetHeight > innerHeight && box.top > menu.offsetHeight ? box.top - menu.offsetHeight - 6 : top)) + "px";
            menu.querySelector("button:enabled:not([hidden])")?.focus({ preventScroll: true });
        };
        menu.addEventListener("keydown", event => {
            if (event.key === "Escape" || event.key === "Tab") {
                if(event.key === "Escape") event.preventDefault();
                dismissMenus(); trigger.focus({preventScroll:true}); return;
            }
            const list = [...menu.querySelectorAll("button:enabled:not([hidden])")];
            const i = list.indexOf(event.target), n = list.length;
            const target = { ArrowDown: (i + 1) % n, ArrowUp: (i + n - 1) % n, Home: 0, End: n - 1 }[event.key];
            if (target !== undefined) { event.preventDefault(); list[target]?.focus(); }
        });
        menu.addEventListener("click", event => {
            if (event.target.closest("button")) {
                dismissMenus();
                trigger.focus({ preventScroll: true });
            }
        }, true);
    }

    linkMenu(find("[data-all]"), find("#x98-backups"));
    function assertActive(device, index) {
        if (stopped || !indexes.includes(index) || !device?.isOnline || keyboard() !== device || slot() !== index)
            throw new Error("Confira o teclado conectado e o slot ativo.");
    }

    async function currentProfile(device, index, entry) {
        assertActive(device, index);
        const snapshot = currentSnapshot();
        const layers = snapshot.configs?.filter(layer => layer.profile === index);
        if (!layers || ![0,1,2,3].every(n => layers.some(layer => layer.sonProfile === n && Array.isArray(layer.configs))))
            throw new Error("Use Ler do teclado antes de salvar os ajustes deste slot.");
        const profile = slotData(snapshot, index, profileName(entry.name || defaultName(index)));
        const lighting = device.deviceType.connect === "usb" ? await requestX98Lighting(device, index) : entry.profile?.lighting;
        assertActive(device, index);
        return safeProfile({ ...profile, reportRate: device.其他设置?.reportRate, lighting });
    }

    async function readDeviceProfile(device,index) {
        assertActive(device,index);
        const data = await usbStep(index,"read",()=>requestX98Snapshot(device,index,
            (phase,result,elapsed)=>recordUsb(index,phase,result,elapsed)));
        assertActive(device,index);
        lastUsbSlot = index;
        let lighting;
        try { lighting = await usbStep(index,"rgb",async()=>safeLighting(await requestX98Lighting(device,index))); }
        catch { /* A confirmed keyboard read can still be used without a lighting snapshot. */ }
        assertActive(device,index);
        return safeProfile({deviceType:{id:deviceId},name:defaultName(index),...data,lighting});
    }

    async function capture(index, entry) {
        const device = keyboard();
        assertActive(device, index);
        if (entry.needsRestore && !await ask("Substituir a cópia importada pelos ajustes atuais do teclado? A cópia anterior ficará arquivada.")) return;
        const profile = await currentProfile(device, index, entry);
        save(index, { name: profile.name, profile });
        status(device.deviceType.connect === "usb" ? "Cópia salva no PC com o RGB atual." : "Cópia salva no PC. Conecte por USB para atualizar o RGB.");
    }

    async function storeOnDevice(index, entry, imported) {
        const device = keyboard();
        assertActive(device, index);
        if (device.deviceType.connect !== "usb") throw new Error("Conecte o teclado por USB.");
        const profile = imported || await currentProfile(device, index, entry);
        if (imported && profile.lighting && profile.lighting.type !== "LightOff" &&
            !device.deviceType.lightLayout?.types?.some(mode => mode.type === profile.lighting.type))
            throw new Error("O efeito RGB é incompatível com o teclado conectado.");
        const origin = imported ? "a cópia do PC" : "os ajustes atuais do app";
        status("Lendo o slot ativo para comparar…");
        const before = await readDeviceProfile(device,index);
        if (profile.reportRate && !before.reportRate) {
            throw new Error("O teclado não confirmou a taxa de atualização atual. Tente ler o slot de novo antes de gravar.");
        }
        const comparison = compareProfiles(before,profile);
        if (!await ask(`Salvar “${profile.name}” no slot ${index + 1} usando ${origin}? Os ajustes correspondentes serão substituídos.`,
            describeBackup(profile), "Salvar no teclado",comparison)) return;
        assertActive(device, index);
        if (!imported && JSON.stringify(slotData(currentSnapshot(), index, profile.name)) !==
            JSON.stringify(safeProfile({...profile, lighting:undefined, reportRate:undefined})))
            throw new Error("Os ajustes mudaram. Confira o perfil e tente novamente.");
        status("Confirmando o slot e guardando a versão anterior…");
        if (!sameValue(before,await readDeviceProfile(device,index))) {
            throw new Error("O conteúdo do teclado mudou durante a revisão. Compare o slot novamente.");
        }
        assertActive(device,index);
        try {
            localStorage.setItem(recoveryKey,JSON.stringify(keepRecovery(readRecovery(),index,before)));
        } catch {
            throw new Error("Não foi possível guardar a versão anterior. A gravação não começou.");
        }
        status("Gravando e conferindo o perfil…");
        await usbStep(index,"write",()=>requestX98Restore(device,index,profile,
            (phase,result,elapsed)=>recordUsb(index,phase,result,elapsed)));
        assertActive(device, index);
        if (imported && profile.lighting) {
            try { await usbStep(index,"rgb",()=>requestX98Lighting(device, index, profile.lighting)); }
            catch (error) { throw new Error("Teclas e ajustes magnéticos gravados. RGB: " + error.message); }
        }
        assertActive(device, index);
        try { save(index, {name:profile.name, profile, needsRestore:false}); }
        catch {
            recordUsb(index,"local","failed",0);
            throw new Error("Perfil gravado no teclado. Não foi possível salvar a cópia no PC.");
        }
        status("Perfil salvo no slot " + (index + 1) + " e no PC" + (profile.lighting ? " com RGB." : "."));
    }

    find("[data-capture]").onclick = () => run(() => capture(active, slots[active]), "Copiando slot…");

    const recoveryDialog = find("[data-recovery-dialog]");
    const diagnosticDialog = find("[data-diagnostic-dialog]");
    const unbindBackdrops = [
        bindX98Backdrop(confirmation,()=>finish(false)),
        bindX98Backdrop(recoveryDialog,()=>recoveryDialog.close()),
        bindX98Backdrop(diagnosticDialog,()=>diagnosticDialog.close())
    ];
    let readingDiagnostics = false;

    function showRecovery() {
        const list = find("[data-recovery-list]");
        list.replaceChildren();
        try {
            for (const item of readRecovery()) {
                const row = document.createElement("div");
                row.className = "x98-tool-row";
                const label = document.createElement("span");
                label.textContent = `Slot ${item.index+1} · ${new Date(item.at).toLocaleString("pt-BR")}${item.profile.lighting ? "" : " · Sem RGB na cópia"}`;
                const canRestore = connected && active === item.index && keyboard()?.deviceType?.connect === "usb";
                const review = button("Revisar e recuperar",()=>{
                    recoveryDialog.close();
                    void run(()=>storeOnDevice(item.index,slots[item.index],item.profile),"Preparando recuperação…");
                },!canRestore);
                row.append(label,review);
                list.append(row);
            }
            if (!list.childElementCount) list.textContent = "O histórico ainda está vazio. A próxima gravação confirmada guardará a versão anterior.";
        } catch (error) {
            list.textContent = error.message;
        }
        recoveryDialog.showModal();
    }

    function refreshDiagnostics(message = "") {
        const device = keyboard();
        const transport = {usb:"USB","24g":"2,4 GHz",bt:"Bluetooth"}[device?.deviceType?.connect]??"indisponível";
        const usbVersion = device?.deviceType?.version?.usb;
        const firmware = Number.isInteger(usbVersion) && usbVersion>0 ?
            `ID${deviceId}_V${usbVersion.toString(16).toUpperCase()}` : null;
        const report = [
            "Attack Shark X98 HE · Driver compatível: v4 3.1.12",
            `Firmware: ${firmware??"indisponível no estado do app"}`,
            `Conexão: ${device?.isOnline?transport:"desconectado"}`,
            `Último slot confirmado nesta sessão: ${lastUsbSlot===null?"—":lastUsbSlot+1}`,
            "",
            ...usbHistory.map(entry=>`Slot ${entry.slot} · ${entry.phase} · ${entry.result} · ${entry.elapsed} ms`)
        ];
        if (!usbHistory.length) report.push("Nenhuma operação USB registrada nesta sessão.");
        find("[data-diagnostic-report]").textContent = report.join("\n");
        find("[data-diagnostic-state]").textContent = message;
        find("[data-retry-read]").disabled = readingDiagnostics || busy || !indexes.includes(active) ||
            !device?.isOnline || device.deviceType?.connect !== "usb";
    }

    find("[data-recover]").onclick = showRecovery;
    find("[data-close-recovery]").onclick = ()=>recoveryDialog.close();
    find("[data-diagnostics]").onclick = () => {
        refreshDiagnostics();
        diagnosticDialog.showModal();
    };
    find("[data-close-diagnostics]").onclick = ()=>diagnosticDialog.close();
    find("[data-copy-diagnostics]").onclick = async () => {
        try {
            await navigator.clipboard.writeText(find("[data-diagnostic-report]").textContent);
            refreshDiagnostics("Diagnóstico copiado.");
        } catch {
            refreshDiagnostics("Não foi possível copiar. Selecione o relatório e use Ctrl+C.");
        }
    };
    find("[data-retry-read]").onclick = async () => {
        if (readingDiagnostics) return;
        readingDiagnostics = true;
        const device = keyboard(), index = slot();
        refreshDiagnostics("Lendo o slot ativo sem gravar…");
        let message;
        try {
            const profile = await readDeviceProfile(device,index);
            message = profile.lighting ? "Leitura de teclas, ajustes magnéticos e RGB confirmada." : "Leitura de teclas e ajustes magnéticos confirmada. RGB indisponível.";
        } catch (error) {
            message = error.message || "A leitura não foi confirmada. Confira a conexão USB.";
        } finally {
            readingDiagnostics = false;
            if (!stopped) refreshDiagnostics(message);
        }
    };

    function appendSlotActions(actions, index, entry) {
        const offline = !connected || index !== active;
        const menu = document.createElement("div");
        menu.className = "x98-files-menu";
        menu.id = "x98-menu-" + index;

        const more = button("", null, busy || !ready);
        more.className = "slot-more";
        more.dataset.focus = "more" + index;
        more.dataset.x98Tip = "Mais ações do slot " + (index + 1);
        more.setAttribute("aria-label", more.dataset.x98Tip);
        more.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3.5"/></svg>';
        linkMenu(more, menu);
        const addAction = (key, label, action, disabled, primary = false, description = label) => {
            if (offline && (key === "restore" || key === "save")) return;
            const main = key === "save";
            const item = iconButton(key, label, action, disabled, index, main && primary, description, true);
            if (main) actions.append(item);
            else {
                const child = item.querySelector("button");
                child.removeAttribute("data-slot");
                child.className = "slot-icon slot-labeled";
                menu.append(child);
            }
        };
        addAction("import", "Importar perfil", () => { importIndex = index; file.click(); }, busy || !ready,
            false, "Importa o JSON para o app. Use Salvar no teclado para concluir a gravação.");
        const usb = keyboard()?.deviceType?.connect === "usb";
        const pending = entry.needsRestore && entry.profile;
        if (usb) {
            addAction("save", "Salvar no teclado", () => run(
                () => storeOnDevice(index, entry, pending || null), "Preparando perfil…"),
                busy || !ready || offline, true, pending
                    ? "Grava o perfil importado neste slot e mantém a cópia no app."
                    : "Grava os ajustes atuais do slot e salva uma cópia no app.");
        } else {
            addAction("save", "Salvar no PC", () => run(() => capture(index, entry)), busy || !ready || offline, false,
                "Salva uma cópia local. Use USB para gravar o perfil no teclado.");
        }
        if (entry.profile) {
            const profile = entry.profile;
            if (usb && !offline) {
                addAction("compare","Comparar com o teclado",()=>run(async()=>{
                    const before = await readDeviceProfile(keyboard(),index);
                    await ask(`Cópia do PC e estado lido do slot ${index+1}.`,describeBackup(profile),"Comparar com o teclado",compareProfiles(before,profile),true);
                },"Lendo o slot ativo para comparar…"),busy || !ready,false,"Mostra diferenças sem gravar.");
            }
            addAction("export", "Exportar perfil", () => exportOne(profile, index), busy || !ready,
                false, "Baixa o backup deste slot como arquivo JSON com o nome do perfil.");
            addAction("publish", "Publicar na Comunidade", () => run(async () => {
                if (!app.currentUser) throw new Error("Entre na sua conta para publicar um perfil.");
                if (!await ask("Publicar “" + profile.name + "” na Comunidade da Attack Shark? Outros usuários poderão baixar os mapeamentos e ajustes magnéticos. O RGB fica no seu backup local.")) return;
                status("Publicando na Comunidade…");
                await publishX98Profile(profile);
                status("Perfil publicado. Para baixá-lo, abra Comunidade → Configurações do teclado → Meus compartilhamentos.");
            }), busy || !ready, false, "Publica os mapeamentos e ajustes magnéticos para outros usuários. O RGB fica no backup local.");
            addAction("remove", "Remover backup", () => run(async () => {
                if (!await ask("Remover e arquivar o backup do slot " + (index + 1) + "? Os backups abaixo sobem uma posição. Use Salvar no teclado para gravar os backups nas novas posições.")) return;
                saveCatalog(addToCatalog(catalog, [profile]));
                const updated = removeSlotBackup(slots, index);
                writeSlots(updated);
                slots = updated;
                editing = null;
                draft = undefined;
                status("Backup arquivado. Perfil 4 ficou disponível. Use Salvar no teclado para gravar os backups nas novas posições.");
            }), busy || !ready, false, "Arquiva a cópia do app e sobe os backups da lista. A memória do teclado só muda ao aplicar um backup.");
            if (!pending && usb) addAction("restore", "Restaurar cópia do PC", () => run(
                () => storeOnDevice(index, entry, profile), "Preparando restauração…"), busy || !ready || offline,
                false, "Substitui os ajustes do slot pela última cópia salva no app.");
        }
        actions.append(more, menu);
    }

    function renderSlotName(cell, index, entry) {
        if (editing !== index) {
            const name = entry.name || defaultName(index);
            const edit = button(name, () => {
                editing = index;
                draft = name;
                render();
                find('[data-focus="name' + index + '"]')?.select();
            }, busy || !ready);
            edit.className = "x98-name";
            edit.removeAttribute("data-slot");
            edit.dataset.focus = "rename" + index;
            edit.dataset.x98Tip = "Renomear perfil";
            edit.setAttribute("aria-label", "Renomear " + name);
            edit.insertAdjacentHTML("beforeend", '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path d="m15 5 4 4M4 20l5-1L21 7l-4-4L5 15Z"/></svg>');
            cell.append(edit);
            return;
        }
        const input = document.createElement("input");
        input.type = "text";
        input.dataset.slot = "input";
        input.maxLength = 64;
        input.value = draft ?? entry.name;
        input.disabled = busy;
        input.dataset.focus = "name" + index;
        input.setAttribute("aria-label", "Nome do slot " + (index + 1));
        input.oninput = () => { draft = input.value; };
        const cancel = () => {
            editing = null;
            draft = undefined;
            render();
            find('[data-focus="rename' + index + '"]')?.focus();
            find('[data-focus="more' + index + '"]')?.focus();
        };
        const commit = () => run(() => {
            const name = profileName(input.value || defaultName(index));
            save(index, { ...entry, name, profile: entry.profile && safeProfile(entry.profile, name) });
            editing = null;
            status("Nome atualizado no app.");
        });
        input.onkeydown = event => {
            if (event.isComposing) return;
            if (event.key === "Enter") void commit();
            if (event.key === "Escape") cancel();
        };
        const controls = document.createElement("div");
        controls.className = "slot-name-edit";
        controls.append(input,
            iconButton("confirm", "Salvar nome", commit, busy, index),
            iconButton("cancel", "Cancelar edição", cancel, busy, index));
        cell.append(controls);
    }

    function render() {
        if (stopped) return;
        dismissMenus();
        panel.setAttribute("aria-busy", String(busy || !ready));
        find("[data-all]").disabled = busy || !ready;
        find("[data-capture]").disabled = busy || !ready || !connected || !indexes.includes(active);
        find("[data-key-test]").disabled = busy || !connected;
        const focus = document.activeElement?.dataset?.focus;
        const body = find("tbody");
        const rows = document.createDocumentFragment();
        for (const index of indexes) {
            const entry = slots[index];
            const row = document.createElement("tr");
            rows.append(row);
            row.toggleAttribute("data-active", index === active);
            const number = row.insertCell();
            number.textContent = String(index + 1);
            if (index === active) {
                const badge = document.createElement("span");
                badge.dataset.slot = "badge";
                badge.dataset.variant = "secondary";
                badge.textContent = "Ativo";
                number.append(badge);
            }
            renderSlotName(row.insertCell(), index, entry);
            const state = row.insertCell();
            state.textContent = !entry.profile ? "Sem backup" : entry.needsRestore ? "Pronto para gravar" : "Salvo";
            if (entry.needsRestore) state.className = "slot-wait";
            if (entry.profile) {
                const rgb = document.createElement("small");
                rgb.textContent = entry.profile.lighting ? "Com RGB" : "Sem RGB";
                state.append(rgb);
            }
            const cell = row.insertCell();
            const actions = document.createElement("div");
            actions.className = "slot-actions";
            cell.append(actions);
            if (index !== active) {
                const activate = button("Ativar", () => run(async () => {
                    await usbStep(index,"activate",()=>activateSlot(index,active));
                    lastUsbSlot = index;
                    active = index;
                    status((entry.name || defaultName(index)) + " ativado.");
                }, "Trocando de perfil…"), busy || !ready || !connected);
                activate.dataset.activate = String(index);
                actions.append(activate);
            }
            appendSlotActions(actions, index, entry);
        }
        body.replaceChildren(rows);
        find("[data-import]").disabled = busy || !ready;
        find("[data-export]").disabled = busy || !ready;
        communityToggle.disabled = busy || !ready;
        drawPickers();
        find(".slot-community button[type=submit]").disabled = busy || !downloads.length;
        find("[data-catalog-export]").hidden = !catalog.length;
        find("[data-catalog-export]").disabled = busy || !ready;
        if (focus) find('[data-focus="' + focus + '"]')?.focus();
    }

    find("[data-cancel]").onclick = () => finish(false);
    find("[data-key-test]").onclick = () => openX98KeyTest();
    find("[data-continue]").onclick = () => finish(true);
    confirmation.oncancel = event => { event.preventDefault(); finish(false); };
    find("[data-community-close]").onclick = () => closeDownloads();
    community.onkeydown = event => {
        if (event.key === "Escape" && !event.defaultPrevented) { event.preventDefault(); closeDownloads(); }
    };
    communityToggle.onclick = () => {
        if (!community.hidden) { closeDownloads(); return; }
        void run(async () => {
            const db = paths.DBPATH;
            const items = await records.getAllItems(db.CONFIG_NEW, db.CONFIG_NEW_BUFFER);
            if (stopped) return;
            downloads = [];
            for (const item of items.sort((a, b) => b.create_at - a.create_at)) {
                if (!/^config(?::|$)/.test(item.screen_type)) continue;
                try {
                    const profile = catalogProfile(decodeProfileX98Record(item.data));
                    downloads.push({ profile, date: item.create_at, record: item });
                } catch { /* Ignore records for other devices or formats. */ }
            }
            selectedDownload = 0;
            destination = indexes.includes(active) ? active : 0;
            community.hidden = false;
            communityToggle.setAttribute("aria-expanded", "true");
            status("");
        }, "Lendo configurações baixadas…");
    };
    removeDownload.onclick = () => {
        const entry = downloads[selectedDownload];
        if (!entry || busy) return;
        void run(async () => {
            if (!await ask("Excluir o download “" + entry.profile.name + "” deste PC?",
                ["Os slots, os backups e a publicação na Comunidade serão preservados."], "Excluir download") || stopped) return;
            const { CONFIG_NEW: meta, CONFIG_NEW_BUFFER: data } = paths.DBPATH;
            const { record } = entry;
            const items = await records.getAllItems(meta, data);
            const current = items.filter(item => item.id === record.id);
            if (stopped || !record.id || current.length !== 1 ||
                current[0].create_at !== record.create_at || current[0].screen_type !== record.screen_type ||
                current[0].data.length !== record.data.length || !current[0].data.every((byte,i) => byte === record.data[i])) {
                throw new Error("A lista mudou. Feche e abra a importação novamente.");
            }
            if (!await records.deleteItem(current[0], meta, data)) {
                const restored = await records.saveItemToDb(current[0], meta, data);
                throw new Error(restored ? "Exclusão cancelada. A cópia foi mantida." : "Não foi possível confirmar a exclusão. Confira a lista.");
            }
            downloads.splice(selectedDownload, 1);
            selectedDownload = Math.max(0, Math.min(selectedDownload, downloads.length - 1));
            status("Download excluído deste PC.");
        });
    };
    community.onsubmit = event => {
        event.preventDefault();
        const entry = downloads[selectedDownload];
        const index = destination;
        if (!entry || !indexes.includes(index)) return;
        void run(async () => {
            if (await saveImported(index, entry.profile)) closeDownloads(false);
        });
    };
    find("[data-import]").onclick = () => { importIndex = null; file.click(); };
    find("[data-export]").onclick = () => download({ format: libraryFormat, version: 3, slots }, "X98-HE-4-perfis.json");
    find("[data-catalog-export]").onclick = () => download({ format: catalogFormat, version: 1, profiles: catalog.map(item => item.profile) }, "X98-HE-biblioteca.json");
    file.onchange = () => {
        const selected = file.files?.[0];
        const index = importIndex;
        file.value = "";
        if (!selected) return;
        void run(async () => {
            if (selected.size > maxFileSize) throw new Error("O arquivo é maior que 8 MB.");
            let data;
            try { data = JSON.parse((await selected.text()).replace(/^\uFEFF/, "")); }
            catch { throw new Error("Escolha um arquivo JSON válido."); }
            if (!object(data)) throw new Error("Escolha um backup de perfil válido.");
            if (index !== null) {
                const profile = importData(data, "", index);
                await saveImported(index, profile);
            } else {
                if (data.format !== libraryFormat) throw new Error("Para importar um perfil individual, use ⋯ → Importar perfil no slot de destino.");
                const imported = data.version === 3 ? normalizeSlots(data.slots) :
                    [1, 2].includes(data.version) && arrayOfRecords(data.profiles, 4) && object(data.aliases)
                        ? mergeLegacy(data.profiles.map(profile => safeProfile(profile)), data.aliases) : null;
                if (!imported) throw new Error("O backup precisa conter até quatro perfis.");
                if (!await ask("Substituir os nomes e backups locais dos quatro slots?")) return;
                saveCatalog(addToCatalog(catalog, slots.flatMap(item => item.profile ? [item.profile] : [])));
                slots = imported.map(item => item.profile ? { ...item, needsRestore: true } : item);
                writeSlots(slots);
                editing = null;
                draft = undefined;
                status("Backup importado no app. Ative cada slot desejado e use Salvar no teclado para gravá-lo.");
            }
        });
    };

    const sync = ({ detail }) => {
        if (detail.device !== keyboard() || active === detail.index) return;
        active = detail.index;
        lastUsbSlot = detail.index;
        if (!busy) render();
    };
    document.addEventListener("pointerdown", dismissOutside, true);
    document.addEventListener("focusin", dismissOutside);
    window.addEventListener("blur", dismissMenus);
    window.addEventListener("resize", dismissMenus);
    host.closest(".attackshark-profile-page")?.addEventListener("scroll", dismissMenus);
    window.addEventListener(profileEvent, sync);
    const timer = setInterval(() => {
        if (document.hidden || keyboard()?.isOnline === connected) return;
        connected = keyboard()?.isOnline;
        active = connected ? slot() : null;
        if (!busy) render();
    }, 1500);
    render();
    status("Carregando perfis…");
    void readSlots().then(value => {
        if (stopped) return;
        slots = value;
        try {
            catalog = readCatalog();
        }
        catch (error) { status(error.message, true); return; }
        ready = true;
        status("");
        render();
    }).catch(error => status(error.message, true));
    return () => {
        stopped = true;
        unbindBackdrops.forEach(unbind=>unbind());
        downloadedProfiles.dispose();
        destinations.dispose();
        finish(false);
        clearInterval(timer);
        window.removeEventListener(profileEvent, sync);
        window.removeEventListener("resize", dismissMenus);
        document.removeEventListener("pointerdown", dismissOutside, true);
        document.removeEventListener("focusin", dismissOutside);
        window.removeEventListener("blur", dismissMenus);
        host.closest(".attackshark-profile-page")?.removeEventListener("scroll", dismissMenus);
        panel.remove();
    };
}
