import { createX98ProfileFeed, readX98CompatiblePage, listX98CommunityProfiles, readX98CommunityProfile, openX98LightingPage, readX98SlotLighting, mountX98Picker, readX98ConfiguredRate, readX98UsbIntervals, formatX98UsbIntervals, x98RateSummary, formatX98RateDiagnostics, perfilState as app, perfilRecords as records, perfilPaths as paths, decodeProfileX98Record, openX98Community, publishX98Profile, requestX98Lighting, requestX98Snapshot, requestX98Restore, selectX98Slot, x98KeyLabel, bindX98Backdrop, x98MountStarBlack, x98BindKeyFeedback, x98EngraveKey, x98KeycapOverlay, x98SpectrumHue } from "./index.b078bf5f.js";

const deviceId = 2964;
const maxFileSize = 8 * 1024 * 1024;
const storageKey = "DeviceTest_02_2964";
const aliasesKey = "attackshark-x98he-slot-names";
const slotsKey = "attackshark-x98he-profiles-v3";
const catalogKey = "attackshark-x98he-library-v1";
const recoveryKey = "attackshark-x98he-recovery-v1";
const artKey = "x98-local-rgb-zones-v1";
const backupJournalKey = "x98-backup-journal-v1";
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

const receiptKey = index => "x98-write-receipt-v1-"+index;
const openReceiptStates = new Set(["pending","partial","unknown","accepted"]);
const receiptWrites = new Set(["mapping","mapping1","mapping2","mapping3","mapping4","magnetic","rate","rgb"]);
const receiptPhases = new Set(["identify","magneticPlan","mapping","mapping1","mapping2","mapping3","mapping4","magnetic","rate","rgb","verify","local"]);
const receiptLabels = {
    pending:"Aguardando conferência", partial:"Parcialmente confirmado", unknown:"Resultado desconhecido",
    failed:"Falha antes da gravação", confirmed:"Confirmado", accepted:"Aceito, conferência USB pendente", reconciled:"Conferido por leitura",
    localFailed:"Confirmado no teclado, cópia no PC pendente"
};
const receiptFields = ["mapping", "magnetic", "lighting", "rate"];

function validWriteExpectation(expected) {
    const hash = value => typeof value === "string" && /^[a-f0-9]{64}$/.test(value);
    return hash(expected?.mapping) && hash(expected.magnetic) &&
        [expected.lighting, expected.rate].every(value => value === undefined || hash(value));
}

function readWriteReceipt(index, storage = localStorage) {
    const raw=storage.getItem(receiptKey(index));
    if(raw==null)return null;
    try {
        const data=JSON.parse(raw);
        if ([1,2].includes(data?.version) && data.slot===index && Array.isArray(data.steps) &&
            Object.hasOwn(receiptLabels,data.result) &&
            (data.version===1 || data.result==="failed" || openReceiptStates.has(data.result) ||
                validWriteExpectation(data.expected))) return data;
    } catch { /* An invalid record also requires a new USB read. */ }
    return {version:1,slot:index,result:"unknown",requiresRGB:true,steps:[]};
}

async function confirmWriteReceipt(index, profile, storage = localStorage) {
    const key = receiptKey(index);
    const raw = storage.getItem(key);
    const receipt = readWriteReceipt(index, storage);
    if (!receipt || !openReceiptStates.has(receipt.result)) return "none";
    if (receipt.version !== 2 || !validWriteExpectation(receipt.expected)) return "no-reference";
    const result = await compareWriteExpectation(receipt.expected, profile);
    if (storage.getItem(key) !== raw) throw new Error("O comprovante mudou durante a conferência. Leia o slot novamente.");
    if (result === "match") {
        storage.setItem(key, JSON.stringify({...receipt, result:"reconciled", reviewed:Date.now()}));
    }
    return result;
}

async function withWriteReceipt(index, kind, action, storage = localStorage) {
    if(openReceiptStates.has(readWriteReceipt(index,storage)?.result)) {
        throw new Error("Use Conferir por USB antes de gravar de novo.");
    }
    const key = receiptKey(index);
    const receipt={version:2,id:crypto.randomUUID(),slot:index,kind,started:Date.now(),result:"pending",steps:[]};
    let saved = storage.getItem(key);
    function persist() {
        if(storage.getItem(key)!==saved)throw new Error("O comprovante mudou durante a gravação.");
        const next=JSON.stringify(receipt);
        storage.setItem(key,next);
        saved=next;
    }
    try { persist(); }
    catch { throw new Error("Sem espaço para guardar o comprovante. A gravação não começou."); }
    let closed=false;
    function step(phase,result,elapsed){
        if(closed||!receiptPhases.has(phase))return;
        const duration=Number.isFinite(elapsed)?Math.max(0,Math.round(elapsed)):0;
        receipt.steps.push({phase,result,ms:duration});
        persist();
    }
    let deviceConfirmed=false;
    async function expect(profile) {
        try {
            const expected = await writeExpectation(profile);
            if (closed) throw new Error("A tentativa de gravação já terminou.");
            if (!validWriteExpectation(expected)) throw new Error("A referência está incompleta.");
            receipt.expected = expected;
            persist();
        } catch (cause) {
            delete receipt.expected;
            throw Object.assign(new Error("Não foi possível registrar os valores esperados. A gravação não começou.", {cause}),
                {outcomeUnknown:false});
        }
    }
    async function verify(profile) {
        if (!validWriteExpectation(receipt.expected) ||
            await compareWriteExpectation(receipt.expected, profile) !== "match") {
            step("verify","failed",0);
            throw new Error("A leitura final não confirmou os valores esperados. Confira o slot antes de gravar novamente.");
        }
        step("verify","ok",0);
        deviceConfirmed=true;
    }
    try {
        const value=await action(step,expect,verify);
        if (!deviceConfirmed) throw new Error("A gravação ficou pendente de conferência por USB.");
        closed=true;
        receipt.result="confirmed";
        receipt.finished=Date.now();
        persist();
        return value;
    } catch(error) {
        closed=true;
        const wrote=receipt.steps.some(item=>receiptWrites.has(item.phase)&&["ok","accepted"].includes(item.result));
        const unknown=error.outcomeUnknown!==false;
        receipt.result=deviceConfirmed?"localFailed":wrote?"partial":unknown?"unknown":"failed";
        receipt.finished=Date.now();
        // If updating the record fails, its durable pending state still blocks a retry.
        try { persist(); } catch { /* The original pending record remains available. */ }
        throw error;
    }
}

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

function safeFnLayers(value) {
    if (value == null) return undefined;
    if (!arrayOfRecords(value, 16)) throw new Error("A cópia das camadas Fn é inválida.");
    const layers = new Set();
    const result = value.map(layer => {
        const {fnSys, profile, configs} = layer;
        const key = fnSys + ":" + profile;
        if (!["win","mac"].includes(fnSys) || !Number.isInteger(profile) || profile < 0 || profile > 7 ||
            layers.has(key) || !arrayOfRecords(configs, 102)) {
            throw new Error("A cópia das camadas Fn é incompatível com o X98 HE.");
        }
        layers.add(key);
        return {fnSys, profile, configs};
    });
    return result.length ? result : undefined;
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
        lighting: safeLighting(data.lighting),
        fnLayers: safeFnLayers(data.fnLayers)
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
        const profile = slotData(json, index, name || `Perfil ${index + 1}`);
        return safeProfile({...profile,fnLayers:json.fnConfigs?.filter(layer=>layer.sonProfile===0&&
            ["win","mac"].includes(layer.fnSys))});
    }
    throw new Error("Selecione um perfil exportado por este painel ou o backup JSON antigo.");
}

const indexes = [0, 1, 2, 3];
const defaultName = index => "Perfil " + (index + 1);
const emptySlots = () => indexes.map(() => ({ name: "", profile: null }));

function removeSlotBackup(slots, index) {
    return slots.map((item, i) => i === index ? { name: item.name, profile: null } : item);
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
        const savedAt = profile && Number.isSafeInteger(item.savedAt) && item.savedAt > 0 && item.savedAt <= 8640000000000000
            ? {savedAt:item.savedAt} : {};
        return { name: name || profile?.name || "", profile, needsRestore: Boolean(profile && item.needsRestore), ...savedAt };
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
    return records.map(({ id, profile, slot }) => ({ id, profile: catalogProfile(profile), slot: indexes.includes(slot) ? slot : undefined }));
}

function canonical(value) {
    if (Array.isArray(value)) return value.map(canonical);
    if (!object(value)) return value;
    return Object.fromEntries(Object.keys(value).sort().map(key => [key,canonical(value[key])]));
}

const sameValue = (left,right) => JSON.stringify(canonical(left)) === JSON.stringify(canonical(right));

async function writeExpectation(profile, fields = receiptFields) {
    const layers = profile.configValuesForAllSonProfiles;
    const magnetic = profile.magnetismModes?.filter(key => key.original !== 0);
    const lighting = profile.lighting;
    const values = {
        mapping: layers?.length === 4 && Array.isArray(profile.value) ?
            [profile.value, ...layers.slice(1)].map(layer => [...keyed(layer)].sort()) : undefined,
        magnetic: magnetic?.length ? [...keyed(magnetic)].sort() : undefined,
        lighting: lighting?.type === "LightOff" ? {type:"LightOff"} :
            lighting?.picture ? {...lighting, picture:[...lighting.picture].sort((a,b)=>a.hid-b.hid || a.index-b.index)} : lighting,
        rate: profile.reportRate > 0 ? profile.reportRate : undefined
    };
    const hashes = await Promise.all(fields.filter(field => values[field] !== undefined).map(async field => {
        const bytes = new TextEncoder().encode(JSON.stringify(canonical(values[field])));
        const digest = await crypto.subtle.digest("SHA-256", bytes);
        return [field, Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2,"0")).join("")];
    }));
    return Object.fromEntries(hashes);
}

async function compareWriteExpectation(expected, profile) {
    const fields = receiptFields.filter(field => expected[field] !== undefined);
    const actual = await writeExpectation(profile, fields);
    if (fields.some(field => actual[field] === undefined)) return "incomplete";
    return fields.every(field => expected[field] === actual[field]) ? "match" : "mismatch";
}

function addToCatalog(catalog, profiles, slot) {
    const known = new Set(catalog.map(item => JSON.stringify(canonical(item.profile))));
    const updated = [...catalog];
    for (const source of profiles) {
        const profile = catalogProfile(source);
        const key = JSON.stringify(canonical(profile));
        if (known.has(key)) continue;
        known.add(key);
        updated.push({ id: crypto.randomUUID(), profile, slot });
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

function backupRecoveryData(storage = localStorage) {
    return {
        format: "x98he-local-recovery-v1",
        records: Object.fromEntries([backupJournalKey,slotsKey,catalogKey,artKey,recoveryKey]
            .map(key => [key,storage.getItem(key)]))
    };
}

function undoBackupTransaction(storage = localStorage) {
    const raw = storage.getItem(backupJournalKey);
    if (raw == null) return false;
    let journal;
    try { journal = JSON.parse(raw); }
    catch (error) { throw new Error("O registro de recuperação do backup está inválido.",{cause:error}); }
    const allowed = new Set([slotsKey,catalogKey,artKey]);
    if (journal?.version !== 1 || !Array.isArray(journal.before) || !journal.before.length ||
        journal.before.some(pair => !Array.isArray(pair) || pair.length !== 2 ||
            !allowed.delete(pair[0]) || (pair[1] !== null && typeof pair[1] !== "string"))) {
        throw new Error("O registro de recuperação do backup está inválido.");
    }
    // Release partially applied values first so the old data can fit again.
    for (const [key] of journal.before) storage.removeItem(key);
    for (const [key,value] of journal.before) {
        if (value !== null) storage.setItem(key,value);
    }
    storage.removeItem(backupJournalKey);
    return true;
}

function commitBackupTransaction(entries, storage = localStorage) {
    undoBackupTransaction(storage);
    const changes = entries.map(([key,value]) => ({key,value:JSON.stringify(value),previous:storage.getItem(key)}))
        .filter(item => item.value !== item.previous);
    if (!changes.length) return false;
    const before = changes.map(({key,previous}) => [key,previous]);
    storage.setItem(backupJournalKey,JSON.stringify({version:1,before}));
    try {
        for (const item of changes) storage.setItem(item.key,item.value);
        // Removing the journal commits the whole change.
        storage.removeItem(backupJournalKey);
    } catch (error) {
        try { undoBackupTransaction(storage); }
        catch { throw new Error("A restauração está pendente. Reabra o app para recuperar as cópias.",{cause:error}); }
        throw new Error("A restauração foi revertida. Confira o espaço no PC e tente novamente.",{cause:error});
    }
    return changes.some(item => item.key === slotsKey);
}

let migration;
async function readSlots() {
    undoBackupTransaction();
    const saved = localStorage.getItem(slotsKey);
    if (saved !== null) {
        return normalizeSlots(JSON.parse(saved));
    }
    migration ??= migrateSlots().finally(() => { migration = undefined; });
    return migration;
}

async function migrateSlots() {
    const pathsToRead = paths.DBPATH;
    let timeout;
    try {
        const items = (await Promise.race([
            records.getAllItems(pathsToRead.CONFIG_NEW, pathsToRead.CONFIG_NEW_BUFFER),
            new Promise((_, reject) => {
                timeout = setTimeout(() => reject(new Error("O driver demorou para ler os perfis. Reabra esta tela para tentar novamente.")), 8000);
            })
        ])) ?? [];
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
const usbRateText = rate => rate > 0 ? new Intl.NumberFormat("pt-BR").format(rate) + " Hz" : "Sem registro";

function describeBackup(profile) {
    const layers = [profile.value, ...profile.configValuesForAllSonProfiles.slice(1, 4)];
    const mappings = layers.reduce((count, layer) => count + layer.length, 0);
    const fnLayers = layers.slice(1).filter(layer=>layer.length).length;
    const macros=new Set(layers.flat().filter(record=>record.type==="ConfigMacro")
        .map(record=>record.macroIndex??JSON.stringify(record.macro??[])));
    return [
        mappings ? `Teclas · ${mappings} registros de configuração` : "Teclas · sem registros de mapeamento",
        fnLayers ? "Mapeamento do slot · "+fnLayers+(fnLayers===1?" camada adicional":" camadas adicionais") : "Mapeamento do slot · camada principal",
        ...(profile.fnLayers ? ["Camada Fn · "+profile.fnLayers.length+(profile.fnLayers.length===1?
            " configuração guardada na cópia":" configurações guardadas na cópia")] : []),
        macros.size ? "Macros · "+macros.size+(macros.size===1?" vinculada":" vinculadas") : "Macros · sem vínculos neste perfil",
        profile.magnetismModes.length ? "Ajustes magnéticos · incluídos" : "Ajustes magnéticos · ausentes",
        ...(profile.reportRate > 0 ? ["Taxa USB global salva · "+usbRateText(profile.reportRate)] : []),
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
    const magnetic = changesIn(before.magnetismModes,after.magnetismModes.filter(key=>key.original!==0),true);
    const rgb = !after.lighting ? "O backup não inclui RGB. A iluminação do teclado será preservada." :
        !before.lighting ? "A leitura do RGB atual ficou indisponível. A cópia de recuperação ficará sem RGB." :
        sameValue(before.lighting,after.lighting) ? "RGB sem diferenças." :
        after.lighting.type === "LightOff" ? "O backup desliga a iluminação." : "O backup altera o efeito ou as cores.";
    const rgbChanged = !before.lighting || !after.lighting || !sameValue(before.lighting,after.lighting);
    const rateChange = after.reportRate > 0 && before.reportRate !== after.reportRate ?
        {from:before.reportRate,to:after.reportRate} : null;
    return {mapping,magnetic,rgb,rgbChanged,rateChange};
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
    duplicate: "M8 8h12v12H8zM4 16V4h12",
    compare: "M8 5h12m-4-4 4 4-4 4M16 19H4m4-4-4 4 4 4",
    capture: "M3 4h18v12H3zM12 16v4m-5 0h10",
    import: "M12 16V4m-5 5 5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4",
    export: "M12 4v12m-5-5 5 5 5-5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4",
    rename: "m14 6 4 4M4 20l4-.8L20 7.2 16.8 4 4.8 16 4 20Z",
    save: "M5 4h12l3 3v13H4V4h1Zm2 0v6h9V4M7 20v-6h10v6",
    restore: "M3 8h18v12H3zM8 12h.01M12 12h.01M16 12h.01M8 16h8m-4-8V3",
    reset: "M3 12a9 9 0 1 1 2.6 6.4M3 5v7h7",
    publish: "M8.6 10.5 15.4 6.5m-6.8 7 6.8 4M9 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm12-7a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm0 14a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z",
    remove: "M4 7h16M9 7V4h6v3m3 0-1 13H7L6 7m4 4v5m4-5v5",
    confirm: "m5 12 4 4L19 6",
    cancel: "m6 6 12 12M18 6 6 18"
};

// ISO USB usage codes in the same order as the X98 HE preview, including the keypad.
const keyRows = [
    [41,58,59,60,61,62,63,64,65,66,67,68,69,76,73,70,71,72],
    [53,30,31,32,33,34,35,36,37,38,39,45,46,42,74,83,84,85,86],
    [43,20,26,8,21,23,28,24,12,18,19,47,48,49,75,95,96,97,87],
    [57,4,22,7,9,10,11,13,14,15,51,52,40,78,92,93,94],
    [225,29,27,6,25,5,17,16,54,55,56,229,82,89,90,91,88],
    [224,227,226,44,230,null,228,80,81,79,98,99]
];
const previewKeys = [
    "Esc .65 F1 F2 F3 F4 .65 F5 F6 F7 F8 .65 F9 F10 F11 F12 .2 Del .2 Ins Prt Scr Paus",
    "~ 1 2 3 4 5 6 7 8 9 0 - = Backspace:2 .2 Home .2 Num / * −",
    "Tab:1.5 Q W E R T Y U I O P [ ] \\:1.5 .2 PgUp .2 7 8 9 +:1:2",
    "Caps:1.75 A S D F G H J K L ; ’ Enter:2.25 .2 PgDn .2 4 5 6",
    "Shift:2.25 Z X C V B N M , . / Shift:1.75 .2 ↑ 1.2 1 2 3 Ent:1:2",
    "Ctrl:1.25 Win:1.25 Alt:1.25 Space:6.25 Alt Fn Ctrl .2 ← ↓ → .2 0:2 ."
];

// Coordinates shared with the Star Black render, grouped by the physical rows above.
const previewGeometry = [
    [["Escape",1,1,40,40],["F1",77,1,40,40],["F2",123,1,40,40],["F3",169,1,40,40],["F4",215,1,40,40],["F5",291,1,40,40],["F6",337,1,40,40],["F7",383,1,40,40],["F8",429,1,40,40],["F9",507,1,40,40],["F10",553,1,40,40],["F11",599,1,40,40],["F12",645,1,40,40],["Delete",699,1,40,40],["Insert",753,1,40,40],["PrintScreen",799,1,40,40],["ScrollLock",845,1,40,40],["Pause",891,1,40,40]],
    [["Backquote",1,56,40,40],["Digit1",47,56,40,40],["Digit2",93,56,40,40],["Digit3",139,56,40,40],["Digit4",185,56,40,40],["Digit5",231,56,40,40],["Digit6",277,56,40,40],["Digit7",323,56,40,40],["Digit8",369,56,40,40],["Digit9",415,56,40,40],["Digit0",461,56,40,40],["Minus",507,56,40,40],["Equal",553,56,40,40],["Backspace",599,56,86,40],["Home",699,56,40,40],["NumLock",753,56,40,40],["NumpadDivide",799,56,40,40],["NumpadMultiply",845,56,40,40],["NumpadSubtract",891,56,40,40]],
    [["Tab",1,102,66,40],["KeyQ",73,102,40,40],["KeyW",119,102,40,40],["KeyE",165,102,40,40],["KeyR",211,102,40,40],["KeyT",257,102,40,40],["KeyY",303,102,40,40],["KeyU",349,102,40,40],["KeyI",395,102,40,40],["KeyO",441,102,40,40],["KeyP",487,102,40,40],["BracketLeft",533,102,40,40],["BracketRight",579,102,40,40],["Backslash",625,102,60,40],["PageUp",699,102,40,40],["Numpad7",753,102,40,40],["Numpad8",799,102,40,40],["Numpad9",845,102,40,40],["NumpadAdd",891,102,40,86]],
    [["CapsLock",1,148,72,40],["KeyA",79,148,40,40],["KeyS",125,148,40,40],["KeyD",171,148,40,40],["KeyF",217,148,40,40],["KeyG",263,148,40,40],["KeyH",309,148,40,40],["KeyJ",355,148,40,40],["KeyK",401,148,40,40],["KeyL",447,148,40,40],["Semicolon",493,148,40,40],["Quote",539,148,40,40],["Enter",585,148,100,40],["PageDown",699,148,40,40],["Numpad4",753,148,40,40],["Numpad5",799,148,40,40],["Numpad6",845,148,40,40]],
    [["ShiftLeft",1,194,92,40],["KeyZ",100,194,40,40],["KeyX",146,194,40,40],["KeyC",192,194,40,40],["KeyV",238,194,40,40],["KeyB",284,194,40,40],["KeyN",330,194,40,40],["KeyM",376,194,40,40],["Comma",422,194,40,40],["Period",468,194,40,40],["Slash",514,194,40,40],["ShiftRight",560,194,79,40],["ArrowUp",653,194,40,40],["Numpad1",753,194,40,40],["Numpad2",799,194,40,40],["Numpad3",845,194,40,40],["NumpadEnter",891,194,40,86]],
    [["ControlLeft",1,240,48,40],["MetaLeft",55,240,48,40],["AltLeft",109,240,48,40],["Space",163,240,292,40],["AltRight",461,240,40,40],["Fn",507,240,40,40],["ControlRight",553,240,40,40],["ArrowLeft",607,240,40,40],["ArrowDown",653,240,40,40],["ArrowRight",699,240,40,40],["Numpad0",753,240,84,40],["NumpadDecimal",845,240,40,40]]
];

const physicalKeyLayout = previewGeometry.flat();

export function x98KeyLayout() {
    return physicalKeyLayout;
}

export function x98MakeColorFill(codes, first, second, pattern) {
    if (pattern === "solid") return new Map();
    const selected = new Set(codes);
    const keys = physicalKeyLayout.filter(([code]) => selected.has(code));
    if (pattern === "alternating") {
        return new Map(keys.map(([code], index) => [code, index % 2 ? second : first]));
    }
    const axis = pattern === "vertical" ? 2 : 1;
    const points = keys.map(key => key[axis] + key[axis+2]/2);
    const start = Math.min(...points), span = Math.max(...points) - start;
    return new Map(keys.map(([code], index) => {
        const position = span > 0 ? (points[index] - start)/span : 0;
        const rgb = [16,8,0].reduce((value, shift) => {
            const a = (first >> shift) & 255, b = (second >> shift) & 255;
            return value | (Math.round(a + (b-a)*position) << shift);
        },0);
        return [code,rgb];
    }));
}

const effectPreviews = {
    LightWave: ["Onda", "wave", "motion", "Wave"],
    LightRipple: ["Ondulação", "radial", "motion", "Ripple"],
    LightRaindrop: ["Gotas", "spark", "motion", "Raindrops"],
    LightSnake: ["Serpente", "snake", "motion", "Snake"],
    LightPressAction: ["Ao pressionar", "press", "reactive", "On press"],
    LightConverage: ["Camadas", "layers", "motion", "Layers"],
    LightSineWave: ["Senoide", "sine", "motion", "Sine wave"],
    LightKaleidoscope: ["Caleidoscópio", "kaleidoscope", "motion", "Kaleidoscope"],
    LightPressActionOff: ["Apagar ao pressionar", "press-off", "reactive", "Off on press"],
    LightLineWave: ["Onda linear", "line", "motion", "Line wave"],
    LightLaser: ["Laser", "laser", "motion", "Laser"],
    LightCircleWave: ["Onda circular", "orbit", "motion", "Circular wave"],
    LightDazzing: ["Cintilação", "dazzle", "motion", "Twinkle"],
    LightRainDown: ["Chuva", "rain", "motion", "Rain"],
    LightMeteor: ["Meteoro", "meteor", "motion", "Meteor"],
    LightAlwaysOn: ["Fixo", null, "color"],
    LightBreath: ["Respiração", "breath", "color", "Breathe"],
    LightNeon: ["Néon", "neon", "color"],
    LightUserPicture: ["Camada personalizada", null, "color"],
    LightMusicFollow2: ["Música", "music", "external"],
    LightScreenColor: ["Cores da tela", "screen", "external"],
    LightOff: ["Desligado", null, "color"]
};

function effectPreview(type) {
    return Object.hasOwn(effectPreviews, type) ? effectPreviews[type] : undefined;
}

export function x98LightingGroup(type) {
    return effectPreview(type)?.[2] ?? "motion";
}

export function x98PerKeyEffects(portuguese) {
    return Object.entries(effectPreviews).flatMap(([type,[name,pattern,group,english]])=>{
        if(group!=="motion"&&group!=="reactive"&&pattern!=="breath")return [];
        return [{type,pattern,group:group==="reactive"?"reactive":"motion",label:portuguese?name:english}];
    });
}

export function x98PerKeyEffectPhases(pattern) {
    return new Map(previewGeometry.flatMap((keys,row)=>keys.map(([code,x,y],column)=>
        [code,effectPhase(pattern,x,y,row,column,0).toFixed(3)])));
}

function effectPhase(pattern, x, y, row, column, variation) {
    const across = x / 932, down = y / 289;
    const radius = Math.min(1, Math.hypot(across - .5, down - .5) * 1.42);
    const angle = (Math.atan2(down - .5, across - .5) / (Math.PI * 2) + 1) % 1;
    const seed = ((row * 67 + column * 31 + column * column * 13) % 101) / 101;
    switch (pattern) {
        case "wave": return [across, 1 - across, down, 1 - down][variation] ?? across;
        case "line": return variation ? 1 - across : across;
        case "radial": return radius;
        case "spark": case "dazzle": return seed;
        case "snake": return variation ? angle : (row + (row % 2 ? 1 - across : across)) / 6;
        case "layers": return Math.abs(down - .5) * 2;
        case "sine": return (across + .18 * Math.sin(down * Math.PI * 2) + 1) % 1;
        case "kaleidoscope": return ((variation ? 1 - radius : radius) + Math.abs(Math.sin(angle * Math.PI * 4)) * .35) % 1;
        case "laser": return (across + down * .2) % 1;
        case "orbit": return variation ? 1 - angle : angle;
        case "rain": return (down + column * .17) % 1;
        case "meteor": return (across * .85 + down * .4) % 1;
        case "music": return (Math.abs(across - .5) + down * .3 + column * .13) % 1;
        case "screen": return across * .75 + down * .25;
        default: return 0;
    }
}
const accentCaps = new Set(["Escape","Space","Enter","NumpadEnter","ArrowUp","ArrowDown","ArrowLeft","ArrowRight"]);
const boardLabels = previewKeys.map(row=>row.split(" ").filter(token=>!/^\.\d/.test(token)&&token!=="1.2").map(token=>token.split(":")[0]));

const previewPaintTargets = new WeakMap();
function paintPreview(board, label, paint, interactive=true, reuse=false) {
    const targets=reuse&&previewPaintTargets.get(board);
    if(targets && targets.root===board.firstElementChild) {
        for(const target of targets.keys){
            const {code,hid,x,y,row,column,node,ink,cap}=target;
            const {color,opacity,phase=0}=paint(code,hid,x,y,row,column);
            if(color!==target.color){
                node.style.setProperty("--x98-led-color",color);
                ink.setAttribute("fill",color);
                cap.setAttribute("stroke",color);
                target.color=color;
            }
            if(opacity!==target.opacity){
                ink.setAttribute("opacity",opacity);
                target.opacity=opacity;
            }
            if(phase!==target.phase){
                node.style.setProperty("--phase",phase.toFixed(3));
                target.phase=phase;
            }
        }
        return;
    }
    let svg = '<svg class="x98-board x98-preview-board" role="img" aria-label="'+label+'" viewBox="-16 -16 964 322" xmlns="http://www.w3.org/2000/svg">' +
        '<rect class="x98-preview-shell" x="-13" y="-12" width="958" height="314" rx="19" fill="#252932"/>';
    previewGeometry.forEach((line,row) => line.forEach(([code,x,y,width,height],column) => {
        const {color,opacity,phase=0}=paint(code,keyRows[row][column],x,y,row,column);
        const key=boardLabels[row][column];
        const accent=accentCaps.has(code);
        svg += '<g data-key="'+code+'" data-accent="'+accent+'" style="--phase:'+phase.toFixed(3)+';--x98-led-color:'+color+'" transform="translate('+x+','+y+')">' +
            '<rect class="x98-led-ink x98-preview-ink" width="'+width+'" height="'+height+'" rx="5" fill="'+color+'" opacity="'+opacity+'"/>' +
            '<rect class="x98-preview-cap" width="'+width+'" height="'+height+'" rx="5" fill="'+(accent?"#bd932c":"#363c48")+'" stroke="'+color+'"/>' +
            '<text x="'+width/2+'" y="'+(height/2+4)+'" text-anchor="middle" font-size="'+(key.length>3?11:14)+'">'+(key==="Space"?"—":key)+'</text></g>';
    }));
    board.innerHTML = svg + "</svg>";
    const root=board.firstElementChild;
    x98MountStarBlack(root);
    const keys=[...previewBoardKeys(root).values()];
    for(const key of keys)x98EngraveKey(key);
    if(interactive)x98BindKeyFeedback(root,keys,false,true);
    if(reuse){
        const nodes=new Map(keys.map(({code,node})=>[code,node]));
        previewPaintTargets.set(board,{root,keys:previewGeometry.flatMap((line,row)=>
            line.map(([code,x,y],column)=>{
                const node=nodes.get(code);
                return {code,x,y,row,column,hid:keyRows[row][column],node,
                    ink:node.querySelector(".x98-preview-ink"),cap:node.querySelector(".x98-preview-cap")};
            }))});
    }
}

function previewBoardKeys(root) {
    const nodes=new Map(Array.from(root.querySelectorAll("[data-key]"),node=>[node.dataset.key,node]));
    return new Map(previewGeometry.flat().map(([code,baseX,baseY,w,h])=>
        [code,{code,node:nodes.get(code),x:0,y:0,w,h,baseX,baseY}]));
}
export function mountX98Activity(board) {
    paintPreview(board, "Prévia reativa das teclas do X98 HE", (_code,_hid,x,y)=>({
        color:"hsl("+x98SpectrumHue(x,y)+", 100%, 59%)",opacity:0
    }),false);
    board.classList.add("x98-activity-board");
    const root=board.firstElementChild,keys=previewBoardKeys(root);
    let previous=new Set(),previousCompleted=new Set();
    return ({pressed,testing,actuation,completed})=>{
        const registered=new Set(pressed);
        const current=new Set([...registered,...(actuation?.keys()??[])]);
        const nextCompleted=completed??new Set();
        for(const code of previousCompleted)if(!nextCompleted.has(code))keys.get(code)?.node.removeAttribute("data-calibrated");
        for(const code of nextCompleted)if(!previousCompleted.has(code))keys.get(code)?.node.setAttribute("data-calibrated","");
        previousCompleted=nextCompleted;
        board.dataset.testing=String(testing);
        for(const code of previous)if(!current.has(code)){
            const key=keys.get(code)?.node;
            key?.removeAttribute("data-down");
            key?.removeAttribute("data-actuated");
        }
        for(const code of current){
            const view=keys.get(code),key=view?.node,motion=actuation?.get(code);
            if(!key)continue;
            if(motion){
                x98KeycapOverlay(root,view);
                key.style.setProperty("--x98-key-depth",`${motion.keycap}px`);
            }else key.style.removeProperty("--x98-key-depth");
            key.setAttribute("data-down","");
            key.toggleAttribute("data-actuated",registered.has(code));
        }
        previous=current;
    };
}

function setPreviewMotion(board,legend,rgb,copyOnly){
    const type=rgb?.type, [name, pattern]=effectPreview(type)??[];
    board.removeAttribute("data-animation");
    board.removeAttribute("data-spectrum");
    board.removeAttribute("data-rgb-reactive");
    board.onclick=null;
    board.onkeydown=null;
    board.removeAttribute("tabindex");
    board.removeAttribute("aria-label");
    const source=copyOnly?"Cópia do PC":"RGB do slot";
    if(!pattern||!rgb.bright){
        if(!legend)return;
        if(rgb&&type!=="LightOff"&&!rgb.bright)legend.textContent=source+" · Brilho zero";
        else if(rgb&&type!=="LightOff"&&type!=="LightAlwaysOn"&&type!=="LightUserPicture"&&!rgb.picture){
            legend.textContent=source+" · Animação indisponível";
            legend.title="A animação é executada pelo teclado ou pelo serviço do fabricante.";
        }
        return;
    }
    if(pattern==="press"||pattern==="press-off"){
        const brightness=.30+Math.min(4,rgb.bright)*.16;
        board.style.setProperty("--x98-reactive-brightness",String(brightness));
        board.dataset.rgbReactive=pattern;
        board.firstElementChild.setAttribute("aria-label","Prévia reativa. Pressione uma tecla ou clique nela.");
        const run=key=>{
            if(!key||board.dataset.suspended==="true")return;
            const ink=key.querySelector(".x98-preview-ink");
            if(!ink)return;
            const offOnPress=pattern==="press-off";
            const idle=offOnPress?brightness:0;
            const active=offOnPress?0:brightness;
            const reduced=matchMedia("(prefers-reduced-motion: reduce)").matches;
            for(const active of ink.getAnimations())active.cancel();
            ink.animate(reduced?[{opacity:active},{opacity:active}]:
                [{opacity:active},{opacity:active,offset:.24},{opacity:idle}],
                {duration:reduced?220:([950,720,550,410,300][rgb.speed]??550),easing:"ease-out"});
        };
        board.onclick=event=>run(event.target.closest("[data-key]"));
        board.onkeydown=event=>{
            if(event.repeat||event.ctrlKey||event.altKey||event.metaKey)return;
            const key=board.querySelector('[data-key="'+CSS.escape(event.code)+'"]');
            if(!key||event.key==="Tab")return;
            event.preventDefault();
            run(key);
        };
        if(legend){
            legend.textContent=name+" · Pressione ou clique numa tecla";
            legend.title="Prévia reativa do efeito. O tempo no teclado pode variar.";
        }
        return;
    }
    board.dataset.animation=pattern;
    const multicolor=rgb.dazzle||pattern==="neon"||pattern==="screen";
    board.dataset.spectrum=String(multicolor);
    board.style.setProperty("--period",String([6,4.8,3.6,2.6,1.8][rgb.speed]??3.6)+"s");
    board.style.setProperty("--intensity",String(.23+Math.min(4,rgb.bright)*.17));
    board.style.setProperty("--paint","#"+rgb.rgb.toString(16).padStart(6,"0"));
    board.dataset.paused=String(matchMedia("(prefers-reduced-motion: reduce)").matches);
    if(legend){
        legend.textContent=name+(multicolor?" · Multicolor":"");
        legend.title="Simulação visual do efeito. O ritmo e as cores podem variar no teclado.";
    }
}
export function previewX98Effect(board,settings){
    // A preview can show a sample when the selected layer has no captured colors.
    // Import and restore still require the full, validated layer.
    const layerWithoutColors=settings.type==="LightUserPicture"&&settings.picture===undefined;
    const lighting=layerWithoutColors
        ? {...safeLighting({...settings,type:"LightAlwaysOn"}),type:settings.type}
        : safeLighting(settings);
    drawBoard(board,null,{profile:{lighting}},0,true,true);
}

function drawBoard(board, legend, entry, index, copyOnly=false, reuse=false) {
    let cached;
    try { if(!copyOnly)cached = safeLighting(readX98SlotLighting()[index]); } catch { /* Ignore invalid local previews. */ }
    if (copyOnly) cached = null;
    const rgb = cached ?? (!entry.needsRestore || copyOnly ? entry.profile?.lighting : undefined);
    const {paint,off,effectName,group,exampleLayer,spectrum,accent,hex}=x98LightingPaint(rgb);
    if(legend){
        const effect = !rgb ? "Prévia padrão · sem dados de RGB" : off ? "Desligado" : rgb.picture?.length ? "Camada " + (rgb.option + 1) :
            exampleLayer ? "Camada "+(rgb.option+1)+" · Exemplo" :
            spectrum ? "Multicolor" : hex(rgb.rgb).toUpperCase();
        legend.textContent = (cached ? "RGB do slot · " : rgb ? "Cópia do PC · " : "") + effect;
        legend.style.setProperty("--swatch", accent);
        legend.title = "Prévia estática das últimas cores salvas. O brilho e as animações podem variar no teclado.";
    }
    board.dataset.rgbRim="";
    paintPreview(board,"Prévia do X98 HE Star Black",paint,true,reuse);
    setPreviewMotion(board,legend,rgb,!cached);
    if(legend&&group==="external")legend.textContent=(effectName??"")+" · Sinal de exemplo";
}

function x98LightingPaint(rgb){
    const hex = value => "#" + value.toString(16).padStart(6,"0");
    const picture = new Map(rgb?.picture?.map(key => [key.hid, key.rgb]));
    const off = !rgb || rgb.type === "LightOff" || !rgb.bright;
    const [effectName,pattern,group]=effectPreview(rgb?.type)??[];
    const exampleLayer = rgb?.type==="LightUserPicture"&&!picture.size;
    const knownColors = Boolean(rgb&&(effectName||picture.size));
    const spectrum = !off && !picture.size && (rgb.dazzle || /Rainbow|Spectrum/i.test(rgb.type));
    const tint = picture.size ? rgb.picture.find(key=>key.rgb)?.rgb : rgb?.rgb;
    const accent = off ? "#a1a6ac" : spectrum ? "#ffcb47" : hex(tint ?? 0);
    const paint=(_code,hid,x,y,row,column)=>{
        if(!rgb)return {color:"hsl("+x98SpectrumHue(x,y)+", 100%, 59%)",opacity:.78};
        const value=picture.get(hid);
        const color=picture.size ? hex(value??0) : exampleLayer ? (["#ffd634","#f57b67","#76c8ed","#cf90e2","#8ad0a7"][(row+rgb.option)%5]) :
            spectrum||pattern==="screen"?"hsl("+Math.round(x/932*320)+" 90% 65%)":accent;
        const phase=effectPhase(pattern,x,y,row,column,rgb?.option);
        return {color,phase,opacity:off||!knownColors||picture.size&&!value?0:.16+rgb.bright*.16};
    };
    return {paint,off,effectName,group,exampleLayer,spectrum,accent,hex};
}

function slotBackupLabel(entry) {
    if (!entry.profile) return "Sem cópia no PC";
    const state = entry.needsRestore ? "Pronto para gravar" : "Cópia no PC";
    return state + (entry.profile.lighting ? " · Com RGB" : " · Sem RGB");
}

export function mountProfiles(host, target, showDownloads, incoming, onDiagnosticEnd) {
    const panel = document.createElement("div");
    panel.className = "attackshark-slots";
    panel.innerHTML = `
        <section class="x98-profile-bank" aria-labelledby="x98-bank-title">
            <header>
                <h1 id="x98-bank-title">Perfis do teclado</h1>
                <div class="slot-actions">
                    <button type="button" data-slot="button" data-variant="outline" data-auto-profiles data-focus="auto" aria-haspopup="dialog">Perfis automáticos</button>
                    <button type="button" data-slot="button" data-variant="outline" data-all data-focus="backup" aria-haspopup="dialog"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h18v5H3zM5 9v11h14V9m-9 4h4"/></svg>Cópias e histórico</button>
                </div>
            </header>
            <div class="x98-bank">
                <nav class="x98-rail" aria-label="Slots do teclado">
                    <h2>Slots do teclado</h2>
                    <div data-slot-list></div>
                    <div class="x98-shortcuts">
                        <button type="button" data-community data-focus="import" aria-expanded="false" aria-controls="x98-community-downloads"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 15v5h16v-5"/></svg>Importar</button>
                    </div>
                </nav>
                <section class="x98-detail" aria-label="Perfil selecionado">
                    <p class="x98-caption"></p>
                    <div class="x98-detail-head"><div class="x98-slot-title"></div><div data-more></div></div>
                    <div class="x98-detail-foot"><div class="x98-copy-meta"><span data-copy-state></span><time data-copy-date hidden></time></div><div class="slot-actions" data-profile-actions></div></div>
                    <div class="x98-board-wrap">
                        <div data-board></div>
                        <div class="x98-board-label"><span data-effect></span><button type="button" data-light>Editar iluminação</button></div>
                    </div>
                </section>
            </div>
            <p role="status" class="slot-status"></p>
            <form id="x98-community-downloads" class="slot-community" aria-labelledby="x98-downloads-title" hidden>
                <div class="x98-download-head">
                    <h3 id="x98-downloads-title" tabindex="-1">Importar perfil</h3>
                    <button type="button" data-slot="button" data-variant="outline" data-close-downloads>Fechar</button>
                </div>
                <div class="slot-actions x98-origins" role="group" aria-label="Origem do perfil">
                    <button type="button" data-slot="button" data-variant="outline" data-origin="arts">Minhas publicações</button>
                    <button type="button" data-slot="button" data-variant="outline" data-origin="like">Favoritos</button>
                    <button type="button" data-slot="button" data-variant="outline" data-origin="local">Neste PC</button>
                </div>
                <p data-import-status role="status"></p>
                <div class="slot-actions">
                    <button type="button" data-slot="button" data-variant="outline" data-local-json hidden>Escolher arquivo</button>
                    <button type="button" data-slot="button" data-variant="outline" data-browse-profiles hidden>Explorar a Comunidade</button>
                    <button type="button" data-slot="button" data-variant="outline" data-import-login hidden>Entrar na conta</button>
                    <button type="button" data-slot="button" data-variant="outline" data-import-retry hidden>Tentar novamente</button>
                </div>
                <div data-download-controls hidden>
                    <div class="x98-download-controls">
                        <div class="x98-download-source">
                            <div class="x98-download-field"><span data-source-label>Perfil</span><div data-download></div></div>
                            <button type="button" class="x98-delete-download" data-remove-download aria-label="Excluir download" data-x98-tip="Excluir esta cópia do PC. Os slots e a publicação online são preservados."><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6h18M9 6V3h6v3m-10 0 1 15h12l1-15M10 10v7m4-7v7"/></svg></button>
                        </div>
                        <div class="x98-download-field"><span>Slot de destino</span><div data-destination></div></div>
                        <button type="submit" data-slot="button" data-variant="default">Copiar para o slot</button>
                    </div>
                </div>
                <button type="button" data-slot="button" data-variant="outline" data-import-more hidden>Carregar mais perfis</button>
            </form>
        </section>
        <dialog data-slot="alert-dialog-content" class="slot-confirm" role="alertdialog" aria-labelledby="x98-confirm-title" aria-describedby="x98-confirm-message">
            <h2 id="x98-confirm-title"></h2><p id="x98-confirm-message"></p>
            <p class="x98-save-warning" hidden></p>
            <details class="x98-save-review">
                <summary>Ver alterações</summary>
                <ul hidden></ul>
                <section class="x98-comparison" hidden></section>
            </details>
            <div class="slot-actions"><button type="button" data-slot="button" data-variant="outline" data-cancel autofocus>Cancelar</button><button type="button" data-slot="button" data-variant="default" data-continue>Confirmar</button></div>
        </dialog>
        <dialog data-slot="alert-dialog-content" class="slot-confirm x98-profile-tool" data-recovery-dialog aria-labelledby="x98-recovery-title">
            <div class="x98-recovery-head">
                <h2 id="x98-recovery-title">Cópias e histórico</h2>
                <button type="button" data-close-recovery aria-label="Fechar"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg></button>
            </div>
            <div class="slot-actions x98-tabs" role="group" aria-label="Cópias e histórico">
                <button type="button" data-tab="copies">Arquivo de backup</button>
                <button type="button" data-tab="history">Versões anteriores</button>
                <button type="button" data-tab="archive">Arquivados</button>
            </div>
            <div data-backup-tools class="x98-backup-tools">
                <p data-coverage></p>
                <button type="button" data-kit>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5"/></svg>
                    <span><strong>Criar backup</strong><small>Salvar as cópias do PC em um arquivo.</small></span>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m9 6 6 6-6 6"/></svg>
                </button>
                <button type="button" data-kit-read>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4v6h6M3.5 10a9 9 0 1 1 1 7M12 7v5l3 2"/></svg>
                    <span><strong>Restaurar de arquivo</strong><small>Verificar o arquivo antes de restaurar no PC.</small></span>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m9 6 6 6-6 6"/></svg>
                </button>
            </div>
            <input type="search" data-search-archive name="searchArchive" aria-label="Pesquisar arquivados" placeholder="Buscar pelo nome do perfil…" autocomplete="off" maxlength="64" hidden>
            <p data-recovery-hint></p>
            <div class="x98-tool-list" data-recovery-list></div>
            <button type="button" data-slot="button" data-variant="outline" data-checkpoint hidden>Recuperar cópias de antes da atualização</button>
            <button type="button" data-slot="button" data-variant="outline" data-catalog-export hidden>Exportar arquivados</button>
        </dialog>
        <dialog data-slot="alert-dialog-content" class="slot-confirm x98-profile-tool" data-diagnostic-dialog aria-labelledby="x98-diagnostic-title">
            <div class="x98-usb-head">
                <h2 id="x98-diagnostic-title">Diagnóstico USB</h2>
                <button type="button" data-close-diagnostics aria-label="Fechar diagnóstico" autofocus>
                    <svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                </button>
            </div>
            <div class="x98-usb-summary">
                <div class="x98-usb-row">
                    <strong>X98 HE</strong>
                    <span data-usb-connection role="status"></span>
                </div>
                <div class="x98-usb-row" data-usb-profile><span>Perfil em uso</span><strong data-usb-name></strong></div>
                <div data-usb-rate>
                    <div class="x98-usb-row"><span data-usb-label></span><strong data-usb-value></strong></div>
                </div>
                <p data-usb-hint></p>
            </div>
            <p data-usb-review></p>
            <details data-usb-details>
                <summary>Detalhes técnicos</summary>
                <div class="x98-usb-row"><span>Firmware</span><strong data-usb-firmware></strong></div>
                <div class="x98-usb-row"><span>Intervalo USB</span><strong data-usb-interval></strong></div>
                <p>É o tempo entre consultas do PC ao teclado. A taxa real de envio das teclas não foi medida.</p>
            </details>
            <p data-diagnostic-state role="status"></p>
            <textarea data-diagnostic-report hidden readonly rows="2" aria-label="Relatório USB"></textarea>
            <div class="slot-actions">
                <button type="button" data-slot="button" data-variant="outline" data-copy-diagnostics>Copiar relatório</button>
                <button type="button" data-slot="button" data-variant="default" data-retry-read>Ler slot ativo</button>
            </div>
        </dialog>
        <input type="file" accept=".json,application/json" hidden>
        <dialog data-slot="alert-dialog-content" class="slot-confirm x98-profile-tool" data-utility aria-labelledby="x98-util-title">
            <h2 id="x98-util-title" data-utility-title></h2>
            <div class="x98-widgets" data-widgets></div>
            <div class="slot-actions"><button type="button" data-slot="button" data-variant="outline" data-utility-close>Fechar</button></div>
        </dialog>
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
    let source = "arts", page = 0, importRequest = 0, importFeed;
    let loadingList = false, moreProfiles = false, listError = "", listOwner;
    const originButtons = Array.from(community.querySelectorAll("[data-origin]"));
    function drawPickers() {
        if (community.hidden) return;
        const protectedMode=window.x98Preview?.transport==="snapshot-only";
        const local = source === "local";
        const signedOut = !local && !app.currentUser;
        const disabled = busy || !downloads.length || signedOut;
        for (const button of originButtons) {
            button.setAttribute("aria-pressed", String(source === button.dataset.origin));
            button.disabled = busy;
        }
        const label = local ? "Perfil neste PC" : source === "arts" ? "Perfil publicado · X98 HE" : "Perfil favorito · X98 HE";
        const emptyMessage = local ? "Nenhum perfil baixado neste PC." : source === "arts" ?
            "Nenhuma publicação compatível com o X98 HE." : "Nenhum favorito compatível com o X98 HE.";
        const message = signedOut ? "Entre na sua conta para ver " + (source === "arts" ? "suas publicações." : "seus favoritos.") :
            listError || (loadingList ? "Carregando perfis…" : downloads.length ? "" : moreProfiles ? "Nenhum perfil X98 HE nas páginas consultadas." : emptyMessage);
        find("[data-import-status]").textContent = message;
        find("[data-import-status]").hidden = !message;
        find("[data-local-json]").hidden = !local;
        find("[data-browse-profiles]").hidden = loadingList;
        find("[data-import-login]").hidden = !signedOut;
        find("[data-import-retry]").hidden = !listError || signedOut || loadingList;
        find("[data-import-more]").hidden = signedOut || !moreProfiles || loadingList || !!listError;
        find("[data-import-more]").disabled = busy;
        find("[data-source-label]").textContent = label;
        find("[data-close-downloads]").disabled = busy;
        find(".slot-community button[type=submit]").disabled = disabled;
        removeDownload.hidden = !local;
        find("#x98-downloads-title").textContent = "Importar perfil";
        find(".slot-community button[type=submit]").textContent = !protectedMode && connected && destination === active &&
            keyboard()?.deviceType?.connect === "usb" ? "Revisar e aplicar" : "Preparar cópia";
        find("[data-download-controls]").hidden = !downloads.length || signedOut;
        const options = downloads.map(({ profile, date, name, publication }, value) => {
            if (!local) return {name:[name,publication.author,publication.date].filter(Boolean).join(" · "),value};
            const ts = Number(date);
            const day = ts > 0 ? new Date(ts < 1e12 ? ts * 1000 : ts) : null;
            const suffix = day && Number.isFinite(+day) ? " (" + day.toLocaleDateString("pt-BR") + ")" : "";
            return { name: profile.name + suffix, value };
        });
        downloadedProfiles.render({
            kind:"download", title:label,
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
    let selectedSlot = editing ?? active ?? 0;
    let importIndex = null;
    let draft;
    let busy = false;
    let ready = false;
    let stopped = false;
    let answer;

    function status(message, error = false) {
        if (stopped) return;
        const node = find(".slot-status");
        node.textContent = message;
        node.toggleAttribute("data-error", error);
        if(error && indexes.includes(active) && needsUsbReview(active)) {
            node.prepend("Slot "+(active+1)+" · ");
            node.append(" ",button("Conferir por USB",openDiagnostics,false));
        }
    }

    function openCommunity(view) {
        try { openX98Community(view); }
        catch (error) { status(error.message, true); }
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
            const caption = document.createElement("span");
            caption.textContent = label;
            node.append(caption);
        }
        const wrapper = document.createElement("span");
        wrapper.className = "slot-tool";
        node.dataset.x98Tip = description;
        node.setAttribute("aria-description", description);
        wrapper.append(node);
        return wrapper;
    }

    function save(index, item, recordCopyTime = true) {
        const previous = slots[index].profile;
        const updatedCatalog = previous && previous !== item.profile && !sameValue(previous,item.profile)
            ? addToCatalog(catalog,[previous],index) : catalog;
        const next = item.profile && recordCopyTime ? {...item,savedAt:Date.now()} : item;
        commitLocalChanges(updatedCatalog,slots.map((value,position) => position === index ? next : value));
        draft = undefined;
    }

    function commitLocalChanges(updatedCatalog, updatedSlots, art) {
        const entries = [[catalogKey,updatedCatalog]];
        if (updatedSlots) entries.push([slotsKey,updatedSlots]);
        if (art) entries.push([artKey,art]);
        const changedSlots = commitBackupTransaction(entries);
        catalog = updatedCatalog;
        if (updatedSlots) slots = updatedSlots;
        if (changedSlots) window.dispatchEvent(new Event("attackshark-x98he-alias-change"));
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
        const {mapping,magnetic,rgb} = comparison;
        summary.textContent = `Mapeamento: ${mapping.length} · Ajustes magnéticos: ${magnetic.length}. ${rgb}`;
        area.append(summary);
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

    function ask(message, details = [], confirm = "Confirmar", comparison = null, viewOnly = false, saveLabel = "Salvar no teclado", options = {}) {
        if (stopped) return Promise.resolve(false);
        status("");
        const saving = Boolean(comparison && !viewOnly);
        const review = find(".x98-save-review");
        review.hidden = !comparison && !details.length;
        review.open = !saving || confirm.startsWith("Aplicar");
        review.querySelector("summary").hidden = !saving;
        const warning = find(".x98-save-warning");
        warning.textContent = saving ? [
            comparison.rgb,
            comparison.rateChange && "A taxa USB global mudará de "+usbRateText(comparison.rateChange.from)+
                " para "+usbRateText(comparison.rateChange.to)+" em todos os slots."
        ].filter(Boolean).join(" ") : "";
        warning.hidden = !warning.textContent;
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
        find("[data-continue]").textContent = options.action ?? (saving ? saveLabel : confirm);
        find("[data-continue]").hidden = viewOnly;
        find("[data-cancel]").textContent = viewOnly ? "Fechar" : "Cancelar";
        confirmation.querySelector("[data-choice]")?.remove();
        const choices=element("div",null,"x98-choices");
        choices.dataset.choice="";
        if(options.rgb){
            const rgb=button("Aplicar só RGB",()=>finish("rgb"),false);
            choices.append(element("p","Só RGB preserva teclas, RT, taxa e o nome do destino. Se houver uma cópia pendente, ela é mantida."),rgb);
        }
        if(options.exportSlots){
            const more=element("details");
            more.append(element("summary","Compatibilidade com versões antigas"));
            const label=element("label",null,"x98-slots-only");
            const input=element("input");
            input.type="checkbox";input.name="slotsOnly";
            label.append(input,element("span","Incluir só os quatro slots (formato antigo)"));
            const description=summary.firstElementChild;
            const normal=description.textContent;
            input.onchange=()=>{
                description.textContent=input.checked?"Só as cópias dos slots. Histórico, arquivados, zonas e cores extras ficam de fora.":normal;
                more.querySelector("summary").textContent=input.checked?"Formato antigo selecionado":"Compatibilidade com versões antigas";
            };
            more.append(label);choices.append(more);
        }
        if(choices.childElementCount)confirmation.insertBefore(choices,find("[data-continue]").parentElement);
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
        window.x98Operation=true;
        status(progress);
        render();
        try { await action(); }
        catch (error) { status(error.message || "Não foi possível concluir.", true); }
        finally {
            busy = false;
            window.x98Operation=false;
            render();
            if (focus) {
                const next = find('[data-focus="' + focus + '"]') ??
                    find('[data-focus="' + focus.replace(/^activate/, "save").replace(/^(name|confirm)/, "rename") + '"]');
                (next ?? find('[data-focus="pick' + selectedSlot + '"]'))?.focus({preventScroll:true});
            }
        }
    }

    function closeDownloads(restoreFocus = true) {
        ++importRequest;
        community.hidden = true;
        communityToggle.setAttribute("aria-expanded", "false");
        downloadedProfiles.render({kind:"download", items:[], disabled:true, title:"Perfil baixado"});
        destinations.render({kind:"destination", items:[], disabled:true, title:"Slot de destino"});
        downloads = [];
        if (restoreFocus) communityToggle.focus();
    }

    async function applyOrPrepare(index, profile, origin) {
        if (profile.fn) throw new Error("Selecione um perfil do teclado.");
        if (window.x98Preview?.transport==="snapshot-only" || index !== active || !connected ||
            keyboard()?.deviceType?.connect !== "usb") return saveImported(index, profile, origin);
        return storeOnDevice(index, slots[index], profile, origin);
    }

    async function saveImported(index, profile, origin) {
        const previous = slots[index].profile;
        const message = previous
            ? `Copiar “${profile.name}” para o slot ${index + 1} no app? A cópia anterior ficará no arquivo.`
            : `Copiar “${profile.name}” para o slot ${index + 1} no app?`;
        const reviewed=slots[index];
        const details=[origin?.label&&"Origem · "+origin.label,"Destino · slot "+(index+1)+" · "+historyName(index),...describeBackup(profile)].filter(Boolean);
        if (!await ask(message,details,"Revisar importação",null,false,undefined,{action:"Preparar no PC"})) return false;
        if (stopped || slots[index]!==reviewed) throw new Error("A cópia do destino mudou. Revise a importação novamente.");
        save(index, { name: profile.name, profile, needsRestore: true });
        selectedSlot = index;
        editing = null;
        status("Backup importado no slot " + (index + 1) + (profile.lighting ? " com RGB." : " sem dados de RGB.") + " Para gravar, use Aplicar no teclado" + (active === index ? "." : " após ativar esse slot."));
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
            // Electron can give a fixed popup the profile panel as its containing block.
            // Measure the local origin and zoom before converting the visible bounds.
            const page = host.closest(".attackshark-profile-page") ?? document.documentElement;
            opened.scrollTop = page.scrollTop;
            const area = page.getBoundingClientRect();
            const anchor = trigger.getBoundingClientRect();
            const left = Math.max(0,area.left) + 8;
            const top = Math.max(0,area.top) + 8;
            const right = Math.min(innerWidth,area.right,area.left + page.clientWidth) - 8;
            const bottom = Math.min(innerHeight,area.bottom) - 8;
            menu.style.left = menu.style.top = "0px";
            menu.style.maxWidth = menu.style.maxHeight = "";
            const origin = menu.getBoundingClientRect();
            const scale = origin.width / menu.offsetWidth || 1;
            menu.style.maxWidth = Math.floor((right-left)/scale) + "px";
            menu.style.maxHeight = Math.floor((bottom-top)/scale) + "px";
            const {width,height} = menu.getBoundingClientRect();
            const below = anchor.bottom + 6;
            const above = anchor.top - 6 - height;
            const y = below+height > bottom && above >= top ? above : below;
            const x = Math.max(left,Math.min(right,anchor.right)-width);
            menu.style.left = (x-origin.left)/scale + "px";
            menu.style.top = (Math.max(top,Math.min(y,bottom-height))-origin.top)/scale + "px";
            (menu.querySelector("button:enabled:not([hidden])") ?? menu).focus({ preventScroll: true });
        };
        menu.addEventListener("keydown", event => {
            if (event.key === "Escape" || event.key === "Tab") {
                if(event.key === "Escape") event.preventDefault();
                dismissMenus(); trigger.focus({preventScroll:true}); return;
            }
            const list = [...menu.querySelectorAll("button:enabled:not([hidden])")];
            if (!list.length) return;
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


    function assertActive(device, index) {
        if (stopped || !indexes.includes(index) || !device?.isOnline || keyboard() !== device || slot() !== index)
            throw new Error("Confira o teclado conectado e o slot ativo.");
    }

    function needsUsbReview(index) {
        return openReceiptStates.has(readWriteReceipt(index)?.result) ||
            (typeof sessionStorage!=="undefined" && !!sessionStorage.getItem("x98-review-"+index));
    }
    function guardWrite(index) {
        if(typeof window!=="undefined"&&window.x98Preview?.transport==="snapshot-only")
            throw Error("Gravação USB bloqueada nesta cópia de teste.");
        if(needsUsbReview(index))throw Error("Use Conferir por USB e leia o slot antes de gravar de novo.");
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
        const reportRate = device.deviceType.connect === "usb" ? readX98ConfiguredRate(device) : device.其他设置?.reportRate;
        const fnLayers = snapshot.fnConfigs.filter(layer=>layer.sonProfile===0&&["win","mac"].includes(layer.fnSys));
        return safeProfile({ ...profile, reportRate, lighting, fnLayers:fnLayers.length ? fnLayers : entry.profile?.fnLayers });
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

    function plannedReceipt(before, plan) {
        const layers = before.configValuesForAllSonProfiles.map((layer,index) => plan.layers[index] ?? layer);
        return {...before, value:layers[0], configValuesForAllSonProfiles:layers,
            magnetismModes:plan.magnetismModes ?? before.magnetismModes};
    }

    async function capture(index, entry) {
        const device = keyboard();
        assertActive(device, index);
        if (entry.needsRestore && !await ask("Substituir a cópia importada pelos ajustes atuais do teclado? A cópia anterior ficará arquivada.")) return;
        const profile = await currentProfile(device, index, entry);
        save(index, { name: profile.name, profile });
        status(device.deviceType.connect === "usb" ? "Cópia salva no PC com o RGB atual." : "Cópia salva no PC. Conecte por USB para atualizar o RGB.");
    }

    async function importPublication({device, index, bytes, publication}) {
        assertActive(device, index);
        if (!app.currentUser) throw new Error("Entre na sua conta para importar um perfil.");
        let decoded;
        try { decoded = decodeProfileX98Record(bytes); }
        catch { throw new Error("Não foi possível ler a publicação. Tente abrir o perfil de novo."); }
        const profile = catalogProfile({...decoded,fnLayers:undefined});
        await storeOnDevice(index, slots[index], profile, {label:"Comunidade",publication});
    }

    async function storeOnDevice(index, entry, imported, origin) {
        guardWrite(index);
        const device = keyboard();
        assertActive(device, index);
        if (device.deviceType.connect !== "usb") throw new Error("Conecte o teclado por USB.");
        let profile = imported || await currentProfile(device, index, entry);
        if (imported && profile.lighting && profile.lighting.type !== "LightOff" &&
            !device.deviceType.lightLayout?.types?.some(mode => mode.type === profile.lighting.type))
            throw new Error("O efeito RGB é incompatível com o teclado conectado.");
        const destination = "slot "+(index+1)+" (“"+(entry.name||defaultName(index))+"”)";
        const publication=origin?.publication;
        const message = publication
            ? ["Perfil público da Comunidade",publication.author,publication.date,publication.version].filter(Boolean).join(" · ")+
                ". Vai substituir os ajustes do "+destination+". A versão anterior ficará no histórico."
            : imported
                ? "A cópia do PC vai substituir os ajustes do "+destination+". A versão anterior ficará no histórico."
                : "Os ajustes do app vão substituir os do "+destination+". Uma cópia ficará no PC.";
        status("Lendo o slot ativo para comparar…");
        const before = await readDeviceProfile(device,index);
        if(!imported)profile={...profile,reportRate:before.reportRate};
        const restoreRate = imported && profile.reportRate > 0;
        const preserveRate = restoreRate && before.reportRate === undefined;
        const changeRate = restoreRate && !preserveRate && before.reportRate !== profile.reportRate;
        const appliedProfile = {...profile,reportRate:changeRate ? profile.reportRate : undefined};
        const comparison = compareProfiles(before,appliedProfile);
        const action = imported ? "Aplicar" : "Salvar";
        const details = [origin?.label&&"Origem · "+origin.label,"Destino · "+destination,...describeBackup(profile)].filter(Boolean);
        if(preserveRate)details.push("A taxa USB global atual está sem confirmação e será preservada.");
        if(imported&&profile.fnLayers)details.push("A configuração Fn fica na cópia do perfil. O teclado usa camadas Fn compartilhadas.");
        const choice=await ask(message,details,action+" “"+profile.name+"” no slot "+(index+1)+"?",comparison,false,
            imported?"Aplicar no teclado":"Salvar no teclado",{rgb:!!(imported&&profile.lighting&&before.lighting)});
        if(!choice)return;
        if(choice==="rgb" && !await ask("Aplicar somente a iluminação no slot "+(index+1)+"?",[
            "Origem · "+profile.name+" · "+describeRGB(profile.lighting),
            "Os mapeamentos, parâmetros magnéticos e a taxa serão preservados."],"Confirmar só RGB"))return;
        assertActive(device, index);
        if (!imported && JSON.stringify(slotData(currentSnapshot(), index, profile.name)) !==
            JSON.stringify(safeProfile({...profile, lighting:undefined, reportRate:undefined, fnLayers:undefined})))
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
        const rgbOnly=choice==="rgb";
        const includeRGB=rgbOnly||!!(imported&&profile.lighting);
        const expected = {...before, lighting:includeRGB ? profile.lighting : before.lighting,
            reportRate:(!rgbOnly && appliedProfile.reportRate) || before.reportRate};
        await withWriteReceipt(index,rgbOnly?"rgb":"profile",
            async (step, expect, verify) => {
                const progress=(phase,result,elapsed)=>{
                    recordUsb(index,phase,result,elapsed);
                    step(phase,result,elapsed);
                };
                if(rgbOnly){
                    await expect(expected);
                    status("Gravando apenas o RGB…");
                    await usbStep(index,"rgb",()=>requestX98Lighting(device,index,profile.lighting));
                    step("rgb","ok",0);
                    const after=await readDeviceProfile(device,index);
                    await verify(after);
                    const name=entry.name||defaultName(index);
                    if(entry.needsRestore)saveCatalog(addToCatalog(catalog,[safeProfile(after,name)],index));
                    else save(index,{name,profile:safeProfile({
                        ...after,reportRate:entry.profile?entry.profile.reportRate:after.reportRate,fnLayers:entry.profile?.fnLayers
                    },name),needsRestore:false});
                    step("local","ok",0);
                    status("RGB confirmado no slot "+(index+1)+". Os demais ajustes foram preservados."+
                        (entry.needsRestore?" A cópia completa continua pendente.":""));
                    return;
                }
                status("Gravando e conferindo o perfil…");
                await usbStep(index,"write",()=>requestX98Restore(device,index,appliedProfile,progress,
                    plan=>expect(plannedReceipt(expected,plan))));
                assertActive(device,index);
                if(includeRGB){
                    status("Aplicando e conferindo RGB…");
                    await usbStep(index,"rgb",()=>requestX98Lighting(device,index,profile.lighting));
                    step("rgb","ok",0);
                }
                await verify(await readDeviceProfile(device,index));
                try { save(index,{name:profile.name,profile,needsRestore:false}); }
                catch(error) {
                    recordUsb(index,"local","failed",0);
                    step("local","failed",0);
                    throw new Error("Perfil gravado no teclado. Não foi possível salvar a cópia no PC.",{cause:error});
                }
                step("local","ok",0);
                status("Perfil salvo no slot "+(index+1)+" e no PC"+(profile.lighting?" com RGB.":"."));
            });
        return true;
    }

    function slotResetLight(device) {
        const {version,lightLayout}=device.deviceType;
        const types=lightLayout?.types??[];
        try{
            const record=JSON.parse(localStorage.getItem("x98-factory-light-2964"));
            if(version?.usb && record?.firmware===version.usb){
                const light=safeLighting(record.lighting);
                // A picture bank is shared. Never overwrite another slot's painting on reset.
                if(light && !light.picture && (light.type==="LightOff"||types.some(item=>item.type===light.type))){
                    return {light,source:"RGB de fábrica registrado neste firmware."};
                }
            }
        }catch{}
        // Match the first X98 HE preset and the native lighting constructor, not the edited UI.
        const first=types[0];
        if(first?.type!=="LightWave")return {source:"RGB preservado. O padrão de iluminação não foi identificado."};
        const light=safeLighting({type:first.type,bright:first.maxValue,speed:first.maxSpeed/2,
            rgb:0xffffff,dazzle:Boolean(first.dazzle),option:0});
        return {light,source:"RGB em Onda multicolorida, primeiro efeito do driver. Não há uma leitura de fábrica confirmada."};
    }

    async function resetSlot(index, entry) {
        guardWrite(index);
        const device=keyboard();
        assertActive(device,index);
        if(device.deviceType.connect!=="usb")throw Error("Conecte por USB.");
        const {light,source}=slotResetLight(device);
        const name=defaultName(index);
        const previous=entry.name||name;
        status("Lendo o slot antes de restaurar…");
        const before=await readDeviceProfile(device,index);
        if(!before.lighting)throw new Error("Não foi possível guardar o RGB atual. A restauração não começou.");
        if(!await ask((previous===name?"":"“"+previous+"” voltará a se chamar “"+name+"”. ")+"As teclas, o acionamento e as zonas mortas voltarão ao padrão. O Rapid Trigger será desligado.",[
            source,
            "Os outros slots, Fn e a taxa USB serão preservados.",
            "Você poderá recuperar a configuração anterior no histórico."
        ],"Restaurar apenas o slot "+(index+1)+"?",null,false,undefined,{action:"Restaurar slot "+(index+1)}))return;
        assertActive(device,index);
        if(!sameValue(before,await readDeviceProfile(device,index)))throw Error("O conteúdo mudou. Confira o slot e tente novamente.");
        guardWrite(index);
        localStorage.setItem(recoveryKey,JSON.stringify(keepRecovery(readRecovery(),index,{...before,name:previous})));
        if(entry.profile)saveCatalog(addToCatalog(catalog,[entry.profile],index));
        assertActive(device,index);
        status("Restaurando as teclas e os ajustes magnéticos…");
        const expected = {...before, lighting:light ?? before.lighting};
        await withWriteReceipt(index,"slot-reset",async (step,expect,verify)=>{
            const progress=(phase,result,elapsed)=>{
                recordUsb(index,phase,result,elapsed);
                step(phase,result,elapsed);
            };
            await usbStep(index,"write",()=>requestX98Restore(device,index,null,progress,
                plan=>expect(plannedReceipt(expected,plan))));
            assertActive(device,index);
            if(light){
                status("Restaurando o RGB do slot…");
                await usbStep(index,"rgb",()=>requestX98Lighting(device,index,light));
                step("rgb","ok",0);
            }
            const after=await readDeviceProfile(device,index);
            await verify(after);
            save(index,{name,profile:safeProfile(after,name),needsRestore:false});
            step("local","ok",0);
            status("Slot "+(index+1)+" restaurado e conferido. "+source);
        });
    }


    const recoveryDialog = find("[data-recovery-dialog]");
    const diagnosticDialog = find("[data-diagnostic-dialog]");
    if (onDiagnosticEnd) {
        for (const child of panel.children) if (child !== diagnosticDialog) child.hidden = true;
        diagnosticDialog.addEventListener("close", () => onDiagnosticEnd(), { once: true });
    }
    const unbindBackdrops = [
        bindX98Backdrop(confirmation,()=>finish(false)),
        bindX98Backdrop(recoveryDialog,()=>recoveryDialog.close()),
        bindX98Backdrop(diagnosticDialog,()=>diagnosticDialog.close())
    ];
    let readingDiagnostics = false;

    // Local operations never target the USB device until the review is accepted.
    const kitFormat = "attack-shark-x98-he-private";
    const utility = find("[data-utility]");
    const widgets = find("[data-widgets]");
    const historyName = i => slots[i].name || defaultName(i);
    const describeRGB = light => !light ? "sem RGB" : light.type==="LightOff" ? "desligado" :
        light.picture ? "camada "+(light.option+1)+" · "+light.picture.length+" teclas" :
        light.dazzle ? "multicolor" : "#"+light.rgb.toString(16).toUpperCase().padStart(6,"0");
    function element(tag,text,cls) {
        const node=document.createElement(tag);
        if (text!=null) node.textContent=text;
        if (cls) node.className=cls;
        return node;
    }
    function tools(title) {
        find("[data-utility-title]").textContent=title;
        widgets.replaceChildren();
        if (!utility.open) utility.showModal();
    }
    find("[data-utility-close]").onclick=()=>utility.close();
    function compareCopies(index) {
        tools("Copiar ou comparar · "+historyName(index));
        const profile = slots[index].profile;
        widgets.append(element("p","Escolha outra posição. As duas cópias ficam no PC até você decidir aplicar uma delas."));
        for (const i of indexes.filter(n=>n!==index)) {
            const target=slots[i];
            const row=element("div",null,"x98-tool-row");
            row.append(element("span","Slot "+(i+1)+" · "+historyName(i)),
                button("Comparar",()=>{
                    utility.close();
                    void run(()=>ask("Origem · "+profile.name+" → Destino · "+target.profile.name,
                        ["RGB · "+describeRGB(profile.lighting)+" → "+describeRGB(target.profile.lighting),
                         "Taxa USB global salva · "+usbRateText(profile.reportRate)+" → "+usbRateText(target.profile.reportRate)],
                        "Comparar cópias do PC", compareProfiles(profile,target.profile),true));
                },!target.profile),
                button("Duplicar aqui",()=>{
                    utility.close();
                    void run(async()=>{
                        const copy=safeProfile(profile,Array.from(profile.name).slice(0,54).join("")+" · Cópia");
                        if (await saveImported(i,copy)) selectedSlot=i;
                    });
                },false));
            widgets.append(row);
        }
    }
    function inspectCopy(index) {
        const profile=slots[index].profile;
        tools("Teclas da cópia · "+historyName(index));
        const input=element("input");
        input.type="search";input.name="searchKeys";input.autocomplete="off";input.placeholder="Procurar tecla, função ou ajuste…";
        input.setAttribute("aria-label",input.placeholder);
        const label=element("label"," Só teclas alteradas ou com RT");
        const filter=element("input");filter.type="checkbox";label.prepend(filter);
        const output=element("div",null,"x98-tool-list");
        output.tabIndex=0;output.setAttribute("aria-label","Teclas da cópia");
        const device=keyboard();
        const fn=device?.KB改键设置?.所有Fn改键信息?.find(group=>group.profile===device.KB改键设置.当前Fn按键层 && group.sonProfile===0)?.configs??[];
        widgets.append(element("p","Mapeamentos e ajustes magnéticos da cópia local. Fn vem da camada atual do dispositivo e fica fora do backup."),input,label,output);
        function refresh(){
            output.replaceChildren();
            const ids=new Set([...keyRows.flat(),...profile.value.map(keyIdentity),...profile.magnetismModes.map(keyIdentity)]);
            const lookup=(a,id)=>a.find(k=>keyIdentity(k)===id);
            for(const id of ids){
                if(!id)continue;
                const key=lookup(profile.value,id), m=lookup(profile.magnetismModes,id), alt=lookup(fn,id);
                const changed=key && (key.type!=="ConfigNormal" || key.value!==id);
                const advanced=m && (m.option && m.option!=="normal" || m.mode && m.mode!=="normal" || m.snapKey);
                if(filter.checked&&!changed&&!m?.fire&&!advanced)continue;
                const pieces=[x98KeyLabel(id),key?mappingLabel(key):"Padrão",alt?"Fn · "+mappingLabel(alt):"",
                    Number.isFinite(m?.travel)?"Acionamento "+m.travel+" mm"+(Number.isFinite(m.liftTravel)?" · Soltura "+m.liftTravel+" mm":""):"",m?.fire?"RT ligado":"",
                    advanced?"Modo "+(m.option||m.mode||"avançado"):"",changed&&advanced?"Confira o conflito entre o mapeamento e o modo avançado.":""];
                const text=pieces.filter(Boolean).join(" · ");
                if(text.toLocaleLowerCase().includes(input.value.trim().toLocaleLowerCase())){
                    const line=element("div",null,"x98-key-summary");
                    line.append(element("strong",x98KeyLabel(id)+(changed?" · Remapeada":"")+(advanced?" · Avançada":"")),
                        element("span",pieces.slice(1).filter(Boolean).join(" · ")));
                    output.append(line);
                }
            }
            if(!output.childElementCount)output.textContent="Nenhuma tecla encontrada.";
        }
        filter.onchange=input.oninput=refresh;
        refresh();input.focus();
    }

    async function digest(data) {
        const bytes=new TextEncoder().encode(JSON.stringify(data));
        if(bytes.length>32*1024*1024)throw Error("Pacote acima de 32 MB. Exporte as cópias por slot.");
        const hash=await crypto.subtle.digest("SHA-256",bytes);
        return Array.from(new Uint8Array(hash),byte=>byte.toString(16).padStart(2,"0")).join("");
    }
    function backupCoverage(){
        const missing=indexes.filter(i=>!slots[i].profile).map(i=>i+1);
        if(!missing.length)return "Os quatro slots têm cópias neste PC.";
        if(missing.length===4)return "Os quatro slots ficarão vazios. O arquivo guardará os demais dados locais.";
        return missing.length===1 ? "O slot "+missing[0]+" ficará vazio no backup." :
            "Os slots "+new Intl.ListFormat("pt-BR").format(missing.map(String))+" ficarão vazios no backup.";
    }
    async function exportKit(){
        const choice=await ask(backupCoverage(),[
            "Inclui as cópias do PC, histórico, arquivados, zonas e cores. Conta, Fn e animações ficam de fora.",
            "O arquivo pode conter macros e não tem senha. Guarde-o em local privado."
        ],"Criar backup",null,false,undefined,{action:"Salvar arquivo",exportSlots:slots.some(item=>item.profile)});
        if(!choice)return;
        if(choice==="slots"){
            const legacy={format:libraryFormat,version:3,slots};
            if(new Blob([JSON.stringify(legacy,null,2)]).size>32*1024*1024)throw Error("Arquivo acima de 32 MB. Exporte cada perfil separadamente.");
            download(legacy,"X98-HE-4-perfis.json");
            status("Arquivo dos quatro slots preparado.");
            return;
        }
        const data={model:deviceId,at:Date.now(),slots,art:JSON.parse(localStorage.getItem("x98-local-rgb-zones-v1")||"null"),archive:catalog.map(item=>item.profile),
            versions:readRecovery().map(item=>({index:item.index,profile:item.profile,at:item.at}))};
        const sum=await digest(data);
        const bundle={format:kitFormat,version:1,data,sum};
        if(new Blob([JSON.stringify(bundle,null,2)]).size>32*1024*1024)throw Error("O pacote ultrapassa 32 MB. Use os arquivos individuais.");
        const copy=JSON.parse(JSON.stringify(bundle));
        normalizeSlots(copy.data.slots);
        if(await digest(copy.data)!==copy.sum)throw Error("Não foi possível validar o backup.");
        download(bundle,"X98-HE-privado-"+new Date().toISOString().slice(0,10)+".json");
        status("Backup preparado e verificado. Guarde o arquivo fora deste PC antes de formatar.");
    }
    async function openKit(json){
        let list, imported=null, art=null;
        if(json.format===catalogFormat && json.version===1 && Array.isArray(json.profiles)){
            list=json.profiles.map(catalogProfile);
        }else if(json.format===kitFormat && json.version===1 && json.data?.model===deviceId){
            if(await digest(json.data)!==json.sum)throw Error("A verificação falhou. O arquivo foi alterado ou está incompleto.");
            imported=normalizeSlots(json.data.slots);
            art=json.data.art;
            if(art&&(!Array.isArray(art.colors)||!Array.isArray(art.zones)||art.zones.length>32||art.colors.length>12||
                !art.colors.every(c=>typeof c==="string"&&/^#[a-f0-9]{6}$/i.test(c))||
                !art.zones.every(z=>typeof z?.name==="string"&&z.name.length<=30&&Array.isArray(z.keys)&&z.keys.length<=256&&z.keys.every(k=>typeof k==="string"&&k.length<=64))))throw Error("Zonas ou cores inválidas.");
            list=[...json.data.archive.map(catalogProfile),...json.data.versions.map(item=>catalogProfile(item.profile))];
        }else if(json.format===libraryFormat){
            imported=json.version===3?normalizeSlots(json.slots):
                [1,2].includes(json.version)&&arrayOfRecords(json.profiles,4)&&object(json.aliases)
                    ?mergeLegacy(json.profiles.map(profile=>catalogProfile(profile)),json.aliases):null;
            if(!imported)throw Error("Formato de backup dos slots incompatível.");
            list=[];
        }else throw Error("Escolha um arquivo de backup do X98 HE.");
        const count=imported?.filter(item=>item.profile).length;
        const details=imported ? [
            "As cópias atuais vão para Arquivados. O teclado só muda quando você aplicar um perfil.",
            ...imported.map((item,i)=>"Slot "+(i+1)+" · "+(item.profile?item.name:"Sem cópia"))
        ]:["Os quatro slots permanecerão como estão."];
        if(list.length)details.push("Perfis para Arquivados, incluindo versões anteriores · "+list.length);
        if(art)details.push("Inclui zonas e cores. Suas zonas com o mesmo nome serão mantidas.");
        if(!await ask(imported?"Substituir as quatro posições do PC? O arquivo contém "+count+(count===1?" perfil.":" perfis."):"Adicionar estes perfis aos arquivados?",
            details,json.format===kitFormat?"Backup verificado":"Arquivo compatível",null,false,undefined,
            {action:imported?"Restaurar no PC":"Adicionar aos arquivados"}))return;
        let mergedArt;
        if(art){
            const old=JSON.parse(localStorage.getItem(artKey)||'{"zones":[],"colors":[]}');
            const zones=[...old.zones];
            const known=new Set(zones.map(item=>item.name));
            for(const zone of art.zones){
                if(known.has(zone.name))continue;
                known.add(zone.name);
                zones.push(zone);
            }
            mergedArt={zones:zones.slice(0,32),colors:[...new Set([...old.colors,...art.colors])].slice(0,12)};
        }
        const replaced = imported ? slots.filter((entry,index) =>
            entry.profile && !sameValue(entry.profile,imported[index].profile)).map(entry=>entry.profile) : [];
        const updatedCatalog=addToCatalog(catalog,[...list,...replaced]);
        const next=imported?.map(item=>({...item,needsRestore:!!item.profile}));
        commitLocalChanges(updatedCatalog,next,mergedArt);
        if(next)editing=null;
        if(!community.hidden)closeDownloads(false);
        status(imported?"Cópias restauradas no PC. Ative o perfil e use Aplicar no teclado.":"Perfis adicionados em Histórico → Arquivados.");
    }
    find("[data-kit]").onclick=()=>{recoveryDialog.close();void run(exportKit);};
    find("[data-kit-read]").onclick=()=>{importIndex=null;file.click();};
    const checkpointKey="x98-local-checkpoint-2964";
    find("[data-checkpoint]").onclick=()=>{recoveryDialog.close();void run(recoverCheckpoint);};
    async function recoverCheckpoint(){
        const record=JSON.parse(localStorage.getItem(checkpointKey));
        const next=normalizeSlots(record.slots).map(item=>({...item,needsRestore:!!item.profile}));
        if(!await ask("Restaurar no PC a cópia de "+new Date(record.at).toLocaleString("pt-BR")+"?",
            ["Substitui as quatro posições no PC. As cópias atuais ficam em Arquivados. O teclado não será alterado."],"Restaurar cópias"))return;
        commitLocalChanges(addToCatalog(catalog,slots.map(s=>s.profile).filter(Boolean)),next);
        editing=null;status("Cópias recuperadas no PC. Revise antes de aplicar.");
    }
    function openRules(){
        tools("Troca por aplicativo");
        const service=window.x98SwitchService;
        if(!service){ widgets.append(element("p","Recurso disponível no aplicativo para Windows."));return; }
        const state=service.read();
        widgets.append(element("p","Opcional · enquanto o driver estiver aberto, o Windows informa apenas o nome do programa em foco. Não há histórico de uso. A troca não grava cópias pendentes."),
            element("p",service.status(),"x98-key-summary"));
        const inputs=indexes.map(i=>{
            const label=element("label","Slot "+(i+1)+" · "+historyName(i));
            const input=element("input");input.value=state.apps[i];input.maxLength=180;input.placeholder="Ex. editor.exe, jogo.exe";
            input.autocomplete="off";label.append(input);widgets.append(label);return input;
        });
        const message=element("p");message.setAttribute("role","alert");
        const save=enabled=>{
            try{service.configure(inputs.map(el=>el.value),enabled);utility.close();status(enabled?"Troca automática ligada. A troca manual pausa a regra.":"Troca automática pausada.");}
            catch(error){message.textContent=error.message}
        };
        const footer=element("div",null,"slot-actions");
        footer.append(button("Pausar",()=>{service.pause();utility.close();status("Perfil fixado. Reative as regras quando quiser.");},false),
            button("Salvar desligado",()=>save(false),false),button("Salvar e ativar",()=>save(true),false,true));
        widgets.append(element("p","Separe os nomes com vírgulas. Ao sair do programa, volta ao slot anterior. Trocar manualmente fixa o novo perfil."),message,footer);
    }


    function showRecovery(tab) {
        const archive = tab === "archive", copies = tab === "copies";
        for (const button of panel.querySelectorAll("[data-tab]")) {
            button.setAttribute("aria-pressed",String(button.dataset.tab === tab));
        }
        recoveryDialog.toggleAttribute("data-files",copies);
        find("[data-backup-tools]").hidden=!copies;
        find("[data-recovery-hint]").hidden=copies;
        find("[data-checkpoint]").hidden=tab!=="history"||!localStorage.getItem(checkpointKey);
        find("[data-catalog-export]").hidden=!archive||!catalog.length;
        if(copies){
            const count=slots.filter(item=>item.profile).length;
            const canExport=count||catalog.length||localStorage.getItem("x98-local-rgb-zones-v1")||![null,"[]"].includes(localStorage.getItem(recoveryKey));
            find("[data-coverage]").textContent=count?count+" de 4 slots com cópia no PC":
                canExport?"Nenhum slot com cópia. Você ainda pode salvar os dados locais.":"Para criar um backup, salve um perfil no PC.";
            find("[data-kit]").disabled=!canExport;
        }else{
            find("[data-recovery-hint]").textContent=archive?"Destino · Slot "+(selectedSlot+1)+" · "+historyName(selectedSlot):
                "Para recuperar uma versão, ative o slot de origem por USB.";
        }
        const list = find("[data-recovery-list]");
        list.replaceChildren();
        list.hidden = copies;
        const search=find("[data-search-archive]");
        search.hidden=!archive||catalog.length<2;
        search.value="";
        search.oninput=null;
        if (archive) {
            const fold=text=>text.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLocaleLowerCase("pt-BR");
            search.oninput=()=>{
                list.replaceChildren();
                const query=fold(search.value.trim());
                for (const item of [...catalog].reverse()) {
                    if(!fold(item.profile.name).includes(query))continue;
                    const row = document.createElement("div");
                    row.className = "x98-tool-row";
                    const label = document.createElement("span");
                    label.textContent = item.profile.name + (indexes.includes(item.slot) ? " · Origem " + (item.slot+1) : "") +
                        (item.profile.lighting ? " · Com RGB" : " · Sem RGB");
                    const index = selectedSlot;
                    row.append(label, button("Usar no slot " + (index+1), () => {
                        recoveryDialog.close();
                        void run(() => applyOrPrepare(index, item.profile));
                    }, busy));
                    list.append(row);
                }
                if(query&&!list.childElementCount)list.textContent="Nenhum perfil encontrado.";
            };
            search.oninput();
            if(!catalog.length){
                find("[data-recovery-hint]").hidden=true;
                list.textContent="Perfis arquivados pelo menu Mais aparecerão aqui.";
            }
        } else if (!copies) try {
            const versions=readRecovery().sort((a,b)=>Number(b.index===active)-Number(a.index===active)||b.at-a.at);
            const date=new Intl.DateTimeFormat("pt-BR",{dateStyle:"short",timeStyle:"medium"});
            for (const item of versions) {
                const row = document.createElement("div");
                row.className = "x98-tool-row";
                const label = document.createElement("span");
                label.append(element("strong",item.profile.name),
                    element("small","Slot "+(item.index+1)+" · "+date.format(item.at)+(item.profile.lighting?"":" · Sem RGB")));
                const available=()=>connected&&active===item.index&&keyboard()?.deviceType?.connect==="usb";
                const review = button(available()?"Revisar e recuperar":"Ver detalhes",()=>{
                    recoveryDialog.close();
                    void run(()=>available()?storeOnDevice(item.index,slots[item.index],item.profile):
                        ask("Para recuperar esta versão, ative o slot "+(item.index+1)+" por USB.",describeBackup(item.profile),
                            item.profile.name,null,true),"Preparando recuperação…");
                },busy);
                row.append(label,review);
                list.append(row);
            }
            if(!list.childElementCount){
                find("[data-recovery-hint]").hidden=true;
                list.textContent="Ao gravar um perfil, a versão anterior aparecerá aqui.";
            }
        } catch (error) {
            list.textContent = error.message;
        }
        if (!recoveryDialog.open) {
            recoveryDialog.showModal();
            const first=find('[data-tab="'+tab+'"]');
            first?.focus();
        }
    }

    let diagnosticUsb;
    function refreshDiagnostics(message = "") {
        const device = keyboard();
        const review = indexes.filter(needsUsbReview).map(i=>i+1);
        const transport = {usb:"USB","24g":"2,4 GHz",bt:"Bluetooth"}[device?.deviceType?.connect]??"indisponível";
        const usbVersion = device?.deviceType?.version?.usb;
        const intervals = device?.isOnline && diagnosticUsb?.device === device ? diagnosticUsb.intervals : [];
        const firmware = Number.isInteger(usbVersion) && usbVersion>0 ?
            `ID${deviceId}_V${usbVersion.toString(16).toUpperCase()}` : null;
        const report = [
            "Attack Shark X98 HE · Modificação __X98_RELEASE__ · Driver compatível: v4 3.1.12",
            `Firmware: ${firmware??"indisponível no estado do app"}`,
            `Conexão: ${device?.isOnline?transport:"desconectado"}`,
            `Último slot confirmado nesta sessão: ${lastUsbSlot===null?"—":lastUsbSlot+1}`,
            "",
            ...(transport === "USB" ? [
                ...formatX98RateDiagnostics(device,intervals),
                ""
            ] : []),
            review.length ? "Releitura necessária · slot "+review.join(", ") : "Sem gravação pendente de conferência.",
            ...usbHistory.map(entry=>`Slot ${entry.slot} · ${entry.phase} · ${entry.result} · ${entry.elapsed} ms`)
        ];
        if (!usbHistory.length) report.push("Nenhuma operação USB registrada nesta sessão.");
        for(const index of indexes){
            const receipt=readWriteReceipt(index);
            if(!receipt)continue;
            const label=receipt.id?" · "+receipt.id:"";
            report.push("Slot "+(index+1)+" · "+receiptLabels[receipt.result]+label);
            if(Number.isFinite(receipt.started))report.push("  Início · "+new Date(receipt.started).toLocaleString("pt-BR"));
            for(const step of receipt.steps){
                const outcome=step.result==="accepted"?"Aceito pelo driver":usbResults[step.result];
                report.push("  "+(usbText[step.phase]??(/^mapping[1-4]$/.test(step.phase)?"Camada "+step.phase.at(-1):"Conferência"))+" · "+(outcome??"Em andamento")+" · "+step.ms+" ms");
            }
        }
        const snapshot = window.x98Preview?.transport==="snapshot-only";
        const wired = device?.isOnline && transport==="USB";
        const knownSlot = device?.isOnline && indexes.includes(active);
        const connection = find("[data-usb-connection]");
        connection.dataset.online = String(Boolean(wired && !snapshot));
        connection.textContent = snapshot ? "Modo protegido" : !device?.isOnline ? "Desconectado" :
            wired ? "Conectado por USB" : transport;
        find("[data-usb-profile]").hidden = !knownSlot;
        find("[data-usb-name]").textContent = knownSlot ? "Slot "+(active+1)+" · "+(slots[active]?.name || defaultName(active)) : "";
        const rate = wired && !snapshot ? x98RateSummary(device) : null;
        find("[data-usb-rate]").hidden = !rate;
        find("[data-usb-label]").textContent = rate?.label ?? "";
        find("[data-usb-value]").textContent = rate?.value ?? "";
        find("[data-usb-hint]").textContent = rate?.hint ?? (snapshot ? "A leitura USB está desativada nesta prévia." :
            "Conecte o teclado pelo cabo USB para conferir a taxa e ler o perfil.");
        find("[data-usb-review]").textContent = review.length ?
            (review.length===1 ? "Gravação pendente de conferência no slot " : "Gravações pendentes de conferência nos slots ")+review.join(", ")+"." : "";
        find("[data-usb-details]").hidden = !rate;
        find("[data-usb-firmware]").textContent = firmware ?? "Indisponível";
        find("[data-usb-interval]").textContent = intervals ? formatX98UsbIntervals(intervals,true,false) : "Verificando…";
        const field = find("[data-diagnostic-report]");
        const text = report.join("\n");
        if(field.value!==text)field.value=text;
        find("[data-diagnostic-state]").textContent = message;
        find("[data-retry-read]").disabled = !rate || !knownSlot || readingDiagnostics || busy;
    }

    find("[data-all]").onclick = () => showRecovery("copies");
    find("[data-auto-profiles]").onclick = () => openRules();
    for (const tab of panel.querySelectorAll("[data-tab]")) tab.onclick = () => showRecovery(tab.dataset.tab);
    find("[data-close-recovery]").onclick = ()=>recoveryDialog.close();
    panel.addEventListener("x98-open-diagnostics",()=>{if(!busy)openDiagnostics()});
    function openDiagnostics() {
        find("[data-usb-details]").open=false;
        find("[data-diagnostic-report]").hidden=true;
        const device = keyboard();
        const usb = diagnosticUsb = window.x98Preview?.transport!=="snapshot-only" && device?.isOnline && device.deviceType?.connect === "usb" ? {device} : undefined;
        refreshDiagnostics();
        diagnosticDialog.showModal();
        if (usb) readX98UsbIntervals(device).then(intervals => {
            if (usb !== diagnosticUsb || !diagnosticDialog.open) return;
            usb.intervals = intervals;
            refreshDiagnostics(find("[data-diagnostic-state]").textContent);
        });
    }
    find("[data-close-diagnostics]").onclick = ()=>diagnosticDialog.close();
    find("[data-copy-diagnostics]").onclick = async () => {
        try {
            await navigator.clipboard.writeText(find("[data-diagnostic-report]").value);
            find("[data-diagnostic-report]").hidden=true;
            refreshDiagnostics("Relatório copiado.");
        } catch {
            refreshDiagnostics("Pressione Ctrl+C para copiar o relatório selecionado.");
            const field=find("[data-diagnostic-report]");
            field.hidden=false;
            field.focus();
            field.select();
        }
    };
    find("[data-retry-read]").onclick = async () => {
        if(window.x98Preview?.transport==="snapshot-only")return;
        if (readingDiagnostics) return;
        readingDiagnostics = true;
        const device = keyboard(), index = slot();
        refreshDiagnostics("Lendo o slot ativo sem gravar…");
        let message;
        try {
            const profile = await readDeviceProfile(device,index);
            message = profile.lighting ? "Leitura de teclas, ajustes magnéticos e RGB confirmada." : "Leitura de teclas e ajustes magnéticos confirmada. RGB indisponível.";
            const outcome = await confirmWriteReceipt(index,profile);
            if (outcome === "match") {
                sessionStorage.removeItem("x98-review-"+index);
                message = "A leitura do slot corresponde aos valores esperados. Uma nova gravação está liberada.";
            } else if (outcome === "mismatch") {
                message = "A leitura divergiu dos valores esperados. O slot continua bloqueado para gravação.";
            } else if (outcome === "incomplete") {
                message = "A leitura ainda está incompleta. O slot continua bloqueado para gravação.";
            } else if (outcome === "no-reference" || needsUsbReview(index)) {
                message = "O comprovante não contém os valores esperados. O slot continua bloqueado para gravação.";
            }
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
        const backup = document.createElement("p");
        backup.className = "x98-backup-info";
        backup.textContent = slotBackupLabel(entry);
        menu.append(backup);

        const more = button("", null, busy || !ready);
        more.className = "slot-more";
        more.dataset.focus = "more" + index;
        more.dataset.x98Tip = "Mais ações do slot " + (index + 1);
        more.setAttribute("aria-label", more.dataset.x98Tip);
        more.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3.5"/></svg>Mais';
        linkMenu(more, menu);
        const addAction = (key, label, action, disabled, primary = false, description = label) => {
            if (offline && key === "save") return;
            const main = key === "save";
            const item = iconButton(key, label, action, disabled, index, main && primary, description, true);
            if (main || key === "capture") actions.append(item);
            else if (key === "publish") actions.prepend(item);
            else {
                const child = item.querySelector("button");
                child.removeAttribute("data-slot");
                child.removeAttribute("data-x98-tip");
                child.className = "slot-icon slot-labeled";
                menu.append(child);
            }
        };
        const usb = keyboard()?.deviceType?.connect === "usb";
        const pending = entry.needsRestore && entry.profile;
        const protectedMode=window.x98Preview?.transport==="snapshot-only";
        if(usb&&!offline){
            addAction("capture","Salvar no PC",()=>run(()=>capture(index,entry),"Copiando slot…"),busy||!ready||protectedMode,false,
                "Lê o slot ativo e guarda uma cópia local.");
        }
        if (usb) {
            addAction("save", pending ? "Aplicar no teclado" : "Salvar no teclado", () => run(
                () => storeOnDevice(index, entry, pending || null), "Preparando perfil…"),
                busy || !ready || offline || protectedMode, true, pending
                    ? "Grava o perfil importado neste slot e mantém a cópia no app."
                    : "Grava os ajustes atuais do slot e salva uma cópia no app.");
        } else {
            addAction("save", "Salvar no PC", () => run(() => capture(index, entry)), busy || !ready || offline || protectedMode, false,
                "Salva uma cópia local. Use USB para gravar o perfil no teclado.");
        }
        if (entry.profile) {
            const profile = entry.profile;
            if (usb && !offline && !pending) {
                addAction("compare", "Revisar cópia do PC",
                    () => run(() => storeOnDevice(index, entry, profile), "Comparando a cópia…"),
                    busy || !ready, false, "Veja as diferenças e cancele para sair sem gravar.");
            }
            addAction("duplicate","Comparar ou duplicar",()=>compareCopies(index),busy || !ready);
            addAction("restore","Ver teclas e Fn",()=>inspectCopy(index),busy || !ready);
            addAction("export", "Exportar perfil", () => exportOne(profile, index), busy || !ready,
                false, "Baixa o backup deste slot como arquivo JSON com o nome do perfil.");
            addAction("publish", "Publicar na Comunidade", () => run(async () => {
                if (!app.currentUser) throw new Error("Entre na sua conta para publicar um perfil.");
                if (!await ask(`Publicar “${profile.name}” na Comunidade da Attack Shark? Qualquer pessoa na Comunidade poderá ver e baixar essa cópia. Confira as macros antes de publicar.`, [...describeBackup(profile),"Origem · cópia do PC do slot "+(index+1)+" · RGB "+describeRGB(profile.lighting),entry.needsRestore?"Essa cópia ainda não foi aplicada ao teclado.":"Confira se a cópia está atualizada."], "Publicar na Comunidade",null,false,undefined,{action:"Publicar para todos"})) return;
                status("Publicando na Comunidade…");
                await publishX98Profile(profile);
                status("Perfil publicado. Abrindo Minhas publicações…");
                openCommunity("arts");
            }), busy || !ready, false, "Publica os ajustes e o RGB que constam no backup.");
            addAction("remove", "Arquivar cópia", () => run(async () => {
                if (!await ask("Arquivar a cópia do slot " + (index+1) + "? O teclado e as posições dos outros perfis serão preservados.", [], "Arquivar cópia")) return;
                saveCatalog(addToCatalog(catalog, [profile], index));
                const updated = removeSlotBackup(slots, index);
                writeSlots(updated);
                slots = updated;
                editing = null;
                draft = undefined;
                status("Cópia arquivada. Os outros slots mantiveram suas posições.");
                const link = button("Ver arquivados", () => showRecovery("archive"), false);
                find(".slot-status").append(" ", link);
            }), busy || !ready);
        }
        const resetAllowed = usb && !offline && window.x98Preview?.transport!=="snapshot-only";
        addAction("reset", "Restaurar padrões do slot", () => run(
            () => resetSlot(index, entry), "Preparando restauração…"), busy || !ready || !resetAllowed,
            false, "Restaura somente o slot ativo e guarda a versão anterior no histórico.");
        const note = document.createElement("p");
        note.className = "x98-reset-hint";
        note.textContent = protectedMode ? "Restauração bloqueada na cópia de teste." :
            !usb || !connected ? "Conecte por USB para restaurar o slot." :
            !resetAllowed ? "Ative este perfil para restaurar o slot." : "Teclas, acionamento e RGB somente deste slot.";
        menu.append(note);
        if (!menu.querySelector("button:enabled")) menu.tabIndex = -1;
        find("[data-more]").replaceChildren(...(menu.childElementCount > 1 ? [more, menu] : []));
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
        };
        const commit = () => run(() => {
            const name = profileName(input.value || defaultName(index));
            save(index, { ...entry, name, profile: entry.profile && safeProfile(entry.profile, name) }, false);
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

    const slotButtons=indexes.map(i=>{
        const pick=button("",()=>{
            selectedSlot=i;
            editing=null;
            draft=undefined;
            status("");
            if(!community.hidden)destination=i;
            render();
            pick.focus({preventScroll:true});
        },true);
        pick.removeAttribute("data-slot");
        pick.className="x98-pick";
        pick.dataset.focus="pick"+i;
        const key=document.createElement("span");
        key.className="x98-slot-key";
        key.textContent=String(i+1);
        const label=document.createElement("span");
        const name=document.createTextNode("");
        const badge=document.createElement("small");
        label.append(name);
        pick.append(key,label);
        return {pick,label,name,badge};
    });
    find("[data-slot-list]").append(...slotButtons.map(({pick})=>pick));

    const copyDate = new Intl.DateTimeFormat("pt-BR",{dateStyle:"short",timeStyle:"short"});
    function render() {
        if (stopped) return;
        dismissMenus();
        panel.setAttribute("aria-busy", String(busy || !ready));
        find("[data-all]").disabled = busy || !ready;
        find("[data-auto-profiles]").disabled = busy || !ready || !window.x98SwitchService;
        const focus = document.activeElement?.dataset?.focus;
        const disabled = busy || !ready;
        if (!indexes.includes(selectedSlot)) selectedSlot = indexes.includes(active) ? active : 0;
        for (const i of indexes) {
            const entry=slots[i],{pick,label,name,badge}=slotButtons[i];
            const current=i===active;
            const title=entry.name||defaultName(i);
            const state=[connected&&current&&"Em uso no teclado",entry.needsRestore&&"Aplicação pendente"].filter(Boolean).join(" · ");
            pick.disabled=disabled;
            pick.setAttribute("aria-pressed",String(i === selectedSlot));
            if(connected&&current)pick.setAttribute("aria-current","true");
            else pick.removeAttribute("aria-current");
            if(name.data!==title)name.data=title;
            if(badge.textContent!==state)badge.textContent=state;
            if(state&&!badge.parentNode)label.append(badge);
            if(!state&&badge.parentNode)badge.remove();
        }
        const index = selectedSlot, entry = slots[index], inUse = connected && index === active;
        const title = find(".x98-slot-title"), actions = find("[data-profile-actions]");
        title.replaceChildren();
        actions.replaceChildren();
        renderSlotName(title, index, entry);
        find(".x98-caption").textContent = "Slot "+(index+1)+" · "+(!connected?"Cópia offline":inUse?"Em uso no teclado":active===null?
            "Slot ativo a confirmar":"Selecionado no app · teclado usa o slot "+(active+1));
        find("[data-copy-state]").textContent = entry.needsRestore ? "Cópia no PC · aplicação pendente" :
            entry.profile ? "Cópia salva no PC" : "Sem cópia no PC";
        const date = find("[data-copy-date]");
        date.hidden = !entry.savedAt;
        if(entry.savedAt){
            date.dateTime=new Date(entry.savedAt).toISOString();
            date.textContent=copyDate.format(entry.savedAt);
        }
        const editLight = find("[data-light]");
        editLight.hidden = !inUse || entry.needsRestore;
        editLight.disabled = disabled;
        find(".x98-preview-options")?.remove();
        drawBoard(find("[data-board]"),find("[data-effect]"),entry,index);
        if (entry.needsRestore) {
            const choices=element("div",null,"x98-preview-options");
            const other=button("Ver cópia pendente",null,disabled);
            let preview=false;
            other.onclick=()=>{
                preview=!preview;
                if(preview) drawBoard(find("[data-board]"),find("[data-effect]"),entry,index,true);
                else drawBoard(find("[data-board]"),find("[data-effect]"),entry,index);
                other.textContent=preview?"Ver RGB do slot":"Ver cópia pendente";
                other.setAttribute("aria-pressed",String(preview));
            };
            choices.append(other);find(".x98-board-label").append(choices);
        }
        if (!inUse && connected) {
            const activate = button("Ativar perfil", () => run(async () => {
                await usbStep(index,"activate",()=>activateSlot(index,active));
                lastUsbSlot = index;
                active = index;
                selectedSlot = index;
                status(entry.needsRestore ? "Slot ativo. A cópia pendente só será gravada ao confirmar Aplicar no teclado." : "");
            }, "Trocando de perfil…"), disabled, true);
            activate.dataset.activate = String(index);
            activate.dataset.focus = "activate" + index;
            actions.append(activate);
        }
        appendSlotActions(actions, index, entry);
        find("[data-local-json]").disabled = disabled;
        find("[data-import-login]").disabled = disabled;
        find("[data-import-retry]").disabled = disabled;
        communityToggle.disabled = busy || !ready;
        find("[data-browse-profiles]").disabled = busy;
        drawPickers();

        if (!catalog.length) find("[data-catalog-export]").hidden = true;
        find("[data-catalog-export]").disabled = busy || !ready;
        if (focus) find('[data-focus="' + focus + '"]')?.focus({preventScroll:true});
    }

    find("[data-cancel]").onclick = () => finish(false);
    find("[data-browse-profiles]").onclick = () => openCommunity("new");
    find("[data-import-login]").onclick = () => {
        try { openX98Community("arts", {source, destination}); }
        catch (error) { status(error.message,true); }
    };
    for (const button of originButtons) button.onclick = () => loadSource(button.dataset.origin);
    find("[data-import-retry]").onclick = () => loadSource(source, page > 0);
    find("[data-import-more]").onclick = () => loadSource(source, true);
    find("[data-local-json]").onclick = () => { importIndex = destination; file.click(); };
    find("[data-light]").onclick = () => {
        try {
            assertActive(keyboard(),selectedSlot);
            openX98LightingPage();
        } catch (error) { status(error.message,true); }
    };
    find("[data-continue]").onclick = () => finish(confirmation.querySelector("[name=slotsOnly]")?.checked?"slots":true);
    confirmation.oncancel = event => { event.preventDefault(); finish(false); };
    community.onkeydown = event => {
        if (!busy && event.key === "Escape" && !event.defaultPrevented) { event.preventDefault(); closeDownloads(); }
    };
    async function readLocalDownloads() {
        const db = paths.DBPATH;
        const items = await records.getAllItems(db.CONFIG_NEW, db.CONFIG_NEW_BUFFER);
        const local = [];
        for (const item of items.sort((a,b) => b.create_at - a.create_at)) {
            if (!/^config(?::|$)/.test(item.screen_type)) continue;
            try { local.push({profile:catalogProfile(decodeProfileX98Record(item.data)), date:item.create_at, record:item}); }
            catch { /* Other devices and formats share this database. */ }
        }
        return local;
    }
    async function loadSource(next, append = false) {
        const request = ++importRequest;
        const owner = app.currentUser;
        source = next;
        listOwner = owner;
        if (!append) {
            importFeed = createX98ProfileFeed();
            downloads = [];
            selectedDownload = 0;
            page = 0;
            moreProfiles = false;
        }
        listError = "";
        loadingList = true;
        drawPickers();
        try {
            if (next === "local") {
                const items = await readLocalDownloads();
                if (request === importRequest && !stopped) downloads = items;
            } else if (owner) {
                const current = () => request === importRequest && !stopped && app.currentUser === owner;
                const nextPage = page + 1;
                const read = rawPage => listX98CommunityProfiles(next, rawPage, current);
                const result = await readX98CompatiblePage(importFeed, nextPage, read, current, items => {
                    downloads = importFeed.items.slice(0, (nextPage - 1) * 10).concat(items);
                    drawPickers();
                });
                if (!result) return;
                moreProfiles = result.more;
                page = nextPage;
            }
        } catch (error) {
            if (request === importRequest) listError = error.message || "Não foi possível carregar os perfis.";
        } finally {
            if (request === importRequest && !stopped) {
                loadingList = false;
                if (next !== "local" && app.currentUser !== owner) void loadSource(source);
                else drawPickers();
            }
        }
    }
    async function openDownloads(moveFocus, initial = app.currentUser ? "arts" : "local", targetSlot = selectedSlot) {
        community.hidden = false;
        communityToggle.setAttribute("aria-expanded", "true");
        destination = targetSlot;
        if (moveFocus) { find("#x98-downloads-title").focus(); community.scrollIntoView({block:"nearest"}); }
        await loadSource(initial);
    }
    find("[data-close-downloads]").onclick = () => closeDownloads();
    communityToggle.onclick = () => {
        if (!community.hidden) closeDownloads();
        else void openDownloads(true);
    };
    removeDownload.onclick = () => {
        const entry = downloads[selectedDownload];
        if (source !== "local" || !entry || busy) return;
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
        let copied = false;
        void run(async () => {
            let applied;
            if (source === "local") applied = await applyOrPrepare(index, entry.profile,{label:"Download neste PC"});
            else {
                const owner = listOwner, device = keyboard();
                if (!owner || owner !== app.currentUser) throw new Error("Sua conta mudou. Abra a lista novamente.");
                const toDevice = window.x98Preview?.transport!=="snapshot-only" && connected && index === active && device?.deviceType?.connect === "usb";
                const profile = catalogProfile(await readX98CommunityProfile(entry.hash));
                if (stopped) return;
                if (app.currentUser !== owner) throw new Error("Sua conta mudou. Abra a lista novamente.");
                const origin={label:source==="like"?"Favoritos":"Minhas publicações",publication:entry.publication};
                if (toDevice) {
                    assertActive(device,index);
                    applied = await storeOnDevice(index,slots[index],profile,origin);
                } else applied = await saveImported(index,profile,origin);
            }
            if (applied) {
                selectedSlot = index;
                copied = true;
                closeDownloads(false);
            }
        }).then(() => {
            if (copied && !stopped) find('[data-focus="' + (active === index ? "save" : "activate") + index + '"]')?.focus();
        });
    };
    find("[data-catalog-export]").onclick = () => download({format:catalogFormat,version:1,profiles:catalog.map(item=>item.profile)}, "X98-HE-biblioteca.json");
    file.onchange = () => {
        const selected=file.files?.[0],index=importIndex;
        file.value="";
        if(!selected)return;
        if(recoveryDialog.open)recoveryDialog.close();
        void run(async()=>{
            if(selected.size>32*1024*1024)throw Error("Arquivo acima de 32 MB.");
            let json;
            try{json=JSON.parse((await selected.text()).replace(/^\uFEFF/,""));}
            catch{throw Error("Escolha um arquivo JSON válido.");}
            if(!object(json))throw Error("Escolha um perfil ou backup do X98 HE.");
            if([libraryFormat,kitFormat,catalogFormat].includes(json.format)){
                await openKit(json);
                return;
            }
            if(selected.size>maxFileSize)throw Error("O perfil individual ultrapassa 8 MB.");
            const target=index??selectedSlot;
            const profile=catalogProfile(importData(json,"",target));
            if(index===null&&!await ask("Este arquivo contém apenas “"+profile.name+"”. Revisar para o slot "+(target+1)+"?",
                ["O teclado e as cópias do PC ainda não foram alterados."],"Perfil individual",null,false,undefined,{action:"Revisar perfil"}))return;
            if(await applyOrPrepare(target,profile,{label:"Arquivo neste PC"}))closeDownloads(false);
        },"Verificando arquivo…");
    };

    const switchRequest = event=>{
        const index=event.detail;
        if(busy||!ready||!connected||editing!==null||!indexes.includes(index)||panel.querySelector("dialog[open]"))return;
        selectedSlot=index;
        render();
        find('[data-activate="'+index+'"]')?.click();
        event.preventDefault();
    };
    panel.addEventListener("x98-select-request",switchRequest);
    const sync = ({ detail }) => {
        if (detail.device !== keyboard() || active === detail.index) return;
        if (!busy && editing === null && !recoveryDialog.open && community.hidden) selectedSlot = detail.index;
        active = detail.index;
        lastUsbSlot = detail.index;
        if(diagnosticDialog.open)refreshDiagnostics();
        if (!busy) render();
    };
    document.addEventListener("pointerdown", dismissOutside, true);
    document.addEventListener("focusin", dismissOutside);
    window.addEventListener("blur", dismissMenus);
    window.addEventListener("resize", dismissMenus);
    const onPanelScroll = event => { if (opened && opened.scrollTop !== event.currentTarget.scrollTop) dismissMenus(); };
    host.closest(".attackshark-profile-page")?.addEventListener("scroll", onPanelScroll);
    window.addEventListener(profileEvent, sync);
    const timer = setInterval(() => {
        if (!busy && !community.hidden && source !== "local" && app.currentUser !== listOwner) void loadSource(source);
        if (document.hidden || keyboard()?.isOnline === connected) return;
        connected = keyboard()?.isOnline;
        active = connected ? slot() : null;
        if(diagnosticDialog.open){
            diagnosticUsb=undefined;
            refreshDiagnostics();
        }
        if (connected && !busy && editing === null && !recoveryDialog.open && community.hidden) selectedSlot = active;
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
        catch (error) { showBackupReadError(error); return; }
        ready = true;
        status("");
        render();
        if (showDownloads==="diagnostics") {
            if (onDiagnosticEnd && (!host.isConnected || document.querySelector("dialog[open]"))) {
                onDiagnosticEnd();
                return;
            }
            openDiagnostics();
            return;
        }
        if (showDownloads==="history") {showRecovery("history");return;}
        if (showDownloads==="backups") {showRecovery("copies");return;}
        if (showDownloads==="auto") {openRules();return;}
        if (incoming) {
            const request = incoming;
            incoming = undefined;
            void run(() => importPublication(request), "Preparando o perfil da Comunidade…");
        } else if (showDownloads) {
            const origin = showDownloads.source === "like" ? "like" : showDownloads === true ? "local" : "arts";
            void openDownloads(true, origin, indexes.includes(showDownloads.destination) ? showDownloads.destination : selectedSlot);
        }
    }).catch(showBackupReadError);
    function showBackupReadError(error) {
        if (stopped) return;
        if (onDiagnosticEnd) {
            onDiagnosticEnd(error);
            return;
        }
        status(error instanceof SyntaxError ? "Não foi possível ler os perfis salvos no PC." : error.message,true);
        find(".slot-status").append(" ",button("Exportar dados para recuperação",exportBackupRecovery,false));
    }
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
        host.closest(".attackshark-profile-page")?.removeEventListener("scroll", onPanelScroll);
        panel.remove();
    };
}


export function openStandaloneDiagnostics(origin) {
    const existing = document.querySelector(".attackshark-profile-page .attackshark-slots");
    if (existing) {
        existing.dispatchEvent(new Event("x98-open-diagnostics"));
        return Promise.resolve();
    }
    const stage = document.querySelector(".x98-stage");
    if (!stage) return Promise.resolve();
    return new Promise((resolve, reject) => {
        const host = document.createElement("div");
        host.className = "x98-standalone-diagnostics";
        stage.append(host);
        let cleanup;
        const finish = error => {
            cleanup?.();
            host.remove();
            if (origin.isConnected) origin.focus({ preventScroll: true });
            if (error) reject(error); else resolve();
        };
        try {
            cleanup = mountProfiles(host, undefined, "diagnostics", undefined, finish);
        } catch (error) {
            finish(error);
        }
    });
}

export function recoverLocalBackup() { return undoBackupTransaction(); }
export function exportBackupRecovery() { download(backupRecoveryData(),"x98he-recuperacao-local.json"); }
