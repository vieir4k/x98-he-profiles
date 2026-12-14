import { perfilState as app, perfilStore as store, perfilRecords as records, perfilPaths as paths, decodeProfileX98Record, requestX98Lighting, selectX98Slot } from "./index.b078bf5f.js";

const deviceId = 2964;
const maxFileSize = 8 * 1024 * 1024;
const storageKey = "DeviceTest_02_2964";
const aliasesKey = "attackshark-x98he-slot-names";
const slotsKey = "attackshark-x98he-profiles-v3";
const catalogKey = "attackshark-x98he-library-v1";
const catalogFormat = "attack-shark-x98-he-catalog";
const format = "attack-shark-x98-he-profile";
const libraryFormat = "attack-shark-x98-he-library";
const keyboard = () => app.getCurrentDevice?.();
const isX98 = () => Number(keyboard()?.deviceType?.id) === deviceId && keyboard()?.deviceType?.type === "keyboard";
const slot = () => Number(keyboard()?.KB改键设置?.当前按键层 ?? 0);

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
        throw new Error("O backup antigo do teclado está incompleto.");
    }
    if (snapshot.磁轴.some(group => !arrayOfRecords(group.modes, 102)) ||
        snapshot.configs.some(group => !arrayOfRecords(group.configs, 102)) ||
        snapshot.fnConfigs.some(group => !arrayOfRecords(group.configs, 102))) {
        throw new Error("O backup antigo não corresponde ao layout esperado.");
    }
    const configs = snapshot.configs.filter(group => group.profile === index);
    return safeProfile({
        deviceType: { id: deviceId },
        name,
        value: configs.find(group => group.sonProfile === 0)?.configs ?? [],
        configValuesForAllSonProfiles: configs.map(group => group.configs),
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

function normalizeSlots(list) {
    if (!Array.isArray(list) || list.length !== 4) throw new Error("O arquivo precisa ter quatro slots.");
    return list.map(item => {
        if (!object(item)) throw new Error("O arquivo contém um slot inválido.");
        const name = item.name ? profileName(item.name) : "";
        const profile = item.profile ? safeProfile(item.profile, name || undefined) : null;
        if (profile?.fn) throw new Error("Use um perfil de teclado, sem backup exclusivo da camada Fn.");
        return { name: name || profile?.name || "", profile };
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
    if (saved !== null) return normalizeSlots(JSON.parse(saved));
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

function activateSlot(index, active) {
    const device = keyboard();
    if (!isX98() || !device?.isOnline) throw new Error("Conecte o X98 HE para trocar de slot.");
    if (index === active && index === slot()) return Promise.resolve();
    return new Promise((resolve, reject) => {
        const finish = error => {
            clearTimeout(timer);
            window.removeEventListener(profileEvent, changed);
            if (error) reject(new Error(error));
            else resolve();
        };
        const changed = ({ detail }) => {
            if (detail.device === device && detail.index === index) finish();
        };
        const timer = setTimeout(() => finish("O teclado não confirmou a troca de slot."), 7000);
        window.addEventListener(profileEvent, changed);
        if (!selectX98Slot(index)) finish("O slot não está disponível.");
    });
}

export function mountProfiles(host, target) {
    const panel = document.createElement("div");
    panel.className = "attackshark-slots";
    panel.innerHTML = `
        <header>
            <div><h1>Perfis do teclado</h1><p>O teclado tem 4 slots na memória interna. Com os atalhos Fn configurados, você pode trocar de slot mesmo com o driver fechado.</p></div>
            <div class="slot-actions"><button type="button" data-import>Importar backup dos 4 slots</button><button type="button" data-export>Exportar os 4 slots</button></div>
        </header>
        <p class="slot-guide"><strong>Importe no slot desejado.</strong> O JSON substitui o backup daquele slot. Para gravar no teclado, ative o slot e use <strong>Restaurar no teclado</strong>.</p>
        <table><thead><tr><th scope="col">Slot</th><th scope="col">Nome</th><th scope="col">Estado</th><th scope="col">Ações</th></tr></thead><tbody></tbody></table>
        <div class="slot-confirm" hidden><p></p><button type="button" data-cancel>Cancelar</button><button type="button" data-continue>Confirmar</button></div>
        <p role="status" class="slot-status"></p>
        <footer><button type="button" data-catalog-export hidden>Exportar perfis arquivados</button></footer>
        <input type="file" accept=".json,application/json" hidden>
    `;
    host.append(panel);

    const find = selector => panel.querySelector(selector);
    const file = find("input[type=file]");
    const confirmation = find(".slot-confirm");
    let slots = emptySlots();
    let catalog = [];
    let active = keyboard()?.isOnline ? slot() : null;
    let connected = keyboard()?.isOnline;
    let editing = indexes.includes(target) ? target : null;
    let importIndex = null;
    let draft;
    let includeRgb = true;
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
        node.textContent = label;
        node.disabled = disabled;
        if (primary) node.className = "slot-primary";
        node.onclick = action;
        return node;
    }

    function save(index, item) {
        const previous = slots[index].profile;
        if (previous && JSON.stringify(previous) !== JSON.stringify(item.profile)) {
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

    function exportOne(profile, name) {
        download({ format, version: profile.lighting ? 2 : 1, profile }, name);
    }

    function ask(message) {
        if (stopped) return Promise.resolve(false);
        confirmation.querySelector("p").textContent = message;
        confirmation.hidden = false;
        find("[data-cancel]").focus();
        return new Promise(resolve => { answer = resolve; });
    }

    function finish(accepted) {
        confirmation.hidden = true;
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

    function editor(index, entry) {
        const row = document.createElement("tr");
        const cell = row.insertCell();
        cell.colSpan = 4;
        cell.className = "slot-editor";
        cell.innerHTML = '<div class="slot-fields"><label>Nome do perfil<input type="text" maxlength="64" data-focus="name"></label><label class="slot-check"><input type="checkbox" data-focus="rgb"> Incluir RGB atual (USB)</label></div><div class="slot-actions"></div>';
        const input = cell.querySelector("input[type=text]");
        input.placeholder = defaultName(index);
        input.value = draft ?? entry.name;
        input.disabled = busy;
        input.oninput = () => { draft = input.value; };
        const rgb = cell.querySelector("input[type=checkbox]");
        rgb.checked = includeRgb;
        rgb.disabled = busy || keyboard()?.deviceType.connect !== "usb";
        rgb.onchange = () => { includeRgb = rgb.checked; };
        const controls = cell.querySelector(".slot-actions");
        const add = (key, ...args) => {
            const node = button(...args);
            node.dataset.focus = key;
            controls.append(node);
        };
        add("rename", "Renomear", () => run(() => {
            const name = profileName(input.value || defaultName(index));
            save(index, { name, profile: entry.profile && safeProfile(entry.profile, name) });
            status("Nome atualizado no app.");
        }), busy);
        add("save", "Salvar do teclado", () => run(async () => {
            const name = profileName(input.value || defaultName(index));
            const device = keyboard();
            if (index !== slot() || !device?.isOnline) throw new Error("Ative este slot para salvar.");
            const profile = slotData(currentSnapshot(), index, name);
            const lighting = rgb.checked && device.deviceType.connect === "usb" ? await requestX98Lighting(device, index) : undefined;
            if (keyboard() !== device || slot() !== index) throw new Error("O slot mudou durante a leitura.");
            save(index, { name, profile: safeProfile({ ...profile, reportRate: device.其他设置?.reportRate, lighting }) });
            status(lighting ? "Backup salvo com RGB." : "Backup salvo.");
        }, "Salvando…"), busy || active !== index || !connected, true);
        if (entry.profile) {
            const profile = entry.profile;
            add("export", "Exportar", () => exportOne(profile, "X98-HE-Perfil-" + (index + 1) + ".json"), busy);
            add("remove", "Remover backup", () => run(async () => {
                if (!await ask("Remover o backup deste slot? Uma cópia ficará nos perfis arquivados.")) return;
                save(index, { name: entry.name, profile: null });
                status("Backup removido do slot. A configuração do teclado permanece ativa.");
            }), busy);
            add("restore", "Restaurar no teclado", () => run(async () => {
                const device = keyboard();
                if (!device?.isOnline || slot() !== index) throw new Error("Ative este slot para restaurar.");
                if (profile.lighting && (device.deviceType.connect !== "usb" ||
                    profile.lighting.type !== "LightOff" && !device.deviceType.lightLayout?.types?.some(mode => mode.type === profile.lighting.type))) {
                    throw new Error("Conecte por USB e confira a compatibilidade do RGB.");
                }
                if (!await ask("Restaurar o backup e substituir os ajustes deste slot" + (profile.lighting ? ", incluindo o RGB salvo?" : "?"))) return;
                if (keyboard() !== device || slot() !== index) throw new Error("O slot ativo mudou.");
                const result = await store.writeConfig(undefined, profile);
                if (result.errCode !== 0) throw new Error("O driver recusou o perfil.");
                if (profile.lighting) {
                    try { await requestX98Lighting(device, index, profile.lighting); }
                    catch (error) { throw new Error("Teclas encaminhadas ao driver. RGB: " + error.message); }
                }
                status(profile.lighting ? "RGB conferido. Teclas encaminhadas ao driver." : "Ajustes encaminhados ao driver.");
            }), busy || active !== index || !connected);
        }
        return row;
    }

    function render() {
        if (stopped) return;
        const focus = document.activeElement.dataset?.focus;
        const body = find("tbody");
        body.replaceChildren();
        for (const index of indexes) {
            const entry = slots[index];
            const row = body.insertRow();
            row.toggleAttribute("data-active", index === active);
            row.insertCell().textContent = String(index + 1);
            row.insertCell().textContent = entry.name || defaultName(index);
            const state = row.insertCell();
            const label = document.createElement("span");
            label.textContent = index === active ? "Ativo" : entry.profile ? "Com backup" : "Sem backup";
            state.append(label);
            const actions = row.insertCell();
            actions.className = "slot-actions";
            if (index !== active) actions.append(button("Ativar", () => run(async () => {
                await activateSlot(index, active);
                active = index;
                status((entry.name || defaultName(index)) + " ativado.");
            }, "Trocando de perfil…"), busy || !ready || !connected));
            const options = button("Opções", () => {
                editing = editing === index ? null : index;
                draft = undefined;
                render();
            }, busy || !ready);
            options.setAttribute("aria-expanded", String(editing === index));
            options.dataset.focus = "slot" + index;
            const importButton = button("Importar JSON", () => { importIndex = index; file.click(); }, busy || !ready);
            importButton.dataset.focus = "import" + index;
            actions.append(importButton, options);
            if (ready && editing === index) body.append(editor(index, entry));
        }
        find("[data-import]").disabled = busy || !ready;
        find("[data-export]").disabled = busy || !ready;
        find("[data-catalog-export]").hidden = !catalog.length;
        find("[data-catalog-export]").disabled = busy || !ready;
        if (focus) find('[data-focus="' + focus + '"]')?.focus();
    }

    find("[data-cancel]").onclick = () => finish(false);
    find("[data-continue]").onclick = () => finish(true);
    confirmation.onkeydown = event => { if (event.key === "Escape") finish(false); };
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
                if (profile.fn) throw new Error("Selecione um perfil do teclado.");
                if (slots[index].profile && !await ask("Substituir o backup de “" + (slots[index].name || defaultName(index)) + "” no slot " + (index + 1) + "? O backup anterior ficará arquivado.")) return;
                save(index, { name: profile.name, profile });
                editing = index;
                status("Backup importado no slot " + (index + 1) + ". Ative o slot e use Restaurar no teclado.");
            } else {
                if (data.format !== libraryFormat) throw new Error("Para importar um perfil individual, use Importar JSON no slot de destino.");
                const imported = data.version === 3 ? normalizeSlots(data.slots) :
                    [1, 2].includes(data.version) && arrayOfRecords(data.profiles, 4) && object(data.aliases)
                        ? mergeLegacy(data.profiles.map(profile => safeProfile(profile)), data.aliases) : null;
                if (!imported) throw new Error("O backup precisa conter até quatro perfis.");
                if (!await ask("Substituir os nomes e backups locais dos quatro slots?")) return;
                saveCatalog(addToCatalog(catalog, slots.flatMap(item => item.profile ? [item.profile] : [])));
                writeSlots(imported);
                slots = imported;
                draft = undefined;
                status("Backup importado. Ative e restaure os slots desejados para gravá-los no teclado.");
            }
        });
    };

    const sync = ({ detail }) => {
        if (detail.device !== keyboard()) return;
        active = detail.index;
        if (!busy) render();
    };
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
        finish(false);
        clearInterval(timer);
        window.removeEventListener(profileEvent, sync);
        panel.remove();
    };
}
