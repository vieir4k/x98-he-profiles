import { perfilState as app, perfilRecords as records, perfilPaths as paths, decodeProfileX98Record, publishX98Profile, requestX98Lighting, requestX98Restore, selectX98Slot } from "./index.b078bf5f.js";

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

const slotIcons = {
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
            <div><h1>Perfis do teclado</h1><p>O teclado tem 4 slots na memória interna. Com os atalhos Fn configurados, você pode trocar de slot mesmo com o driver fechado.</p></div>
            <div class="slot-actions"><button type="button" data-community aria-expanded="false" aria-controls="x98-community-downloads">Usar download da Comunidade</button><button type="button" data-import>Importar backup dos 4 slots</button><button type="button" data-export>Exportar os 4 slots</button></div>
        </header>
        <div class="slot-guide">
            <p><strong>Criar backup</strong> copia os ajustes atuais do teclado para o app. Por USB, inclui o RGB atual.</p>
            <p><strong>Aplicar no teclado</strong> grava o backup do app na memória do slot ativo.</p>
        </div>
        <form id="x98-community-downloads" class="slot-community" hidden>
            <p>Baixe a configuração em <strong>Comunidade → Compartilhamento de configuração</strong> e volte aqui para escolher o slot.</p>
            <div class="slot-actions">
                <label>Configuração baixada <select name="profile" required></select></label>
                <label>Slot de destino <select name="destination" required></select></label>
                <button type="submit">Copiar para o slot</button>
                <button type="button" data-community-close>Fechar</button>
            </div>
        </form>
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
    const community = find("#x98-community-downloads");
    const communityToggle = find("[data-community]");
    const downloadedProfiles = community.elements.namedItem("profile");
    const destinations = community.elements.namedItem("destination");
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
        node.textContent = label;
        node.disabled = disabled;
        if (primary) node.className = "slot-primary";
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
        const tooltip = document.createElement("span");
        tooltip.className = "slot-tooltip";
        tooltip.id = "x98-tip-" + key + "-" + index;
        tooltip.setAttribute("role", "tooltip");
        tooltip.textContent = description;
        node.setAttribute("aria-describedby", tooltip.id);
        wrapper.append(node, tooltip);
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

    function closeDownloads(restoreFocus = true) {
        community.hidden = true;
        communityToggle.setAttribute("aria-expanded", "false");
        downloadedProfiles.replaceChildren();
        downloads = [];
        if (restoreFocus) communityToggle.focus();
    }

    async function saveImported(index, profile) {
        if (profile.fn) throw new Error("Selecione um perfil do teclado.");
        if (slots[index].profile && !await ask("Substituir o backup de “" + (slots[index].name || defaultName(index)) + "” no slot " + (index + 1) + "? O backup anterior ficará arquivado.")) return false;
        save(index, { name: profile.name, profile, needsRestore: true });
        editing = null;
        status("Backup importado no slot " + (index + 1) + (profile.lighting ? " com RGB." : " sem dados de RGB.") + " Para gravar, use Aplicar no teclado" + (active === index ? "." : " após ativar esse slot."));
        return true;
    }

    function appendSlotActions(actions, index, entry) {
        const offline = !connected || index !== active;
        const addAction = (key, label, action, disabled, primary = false, description = label, showLabel = false) => {
            actions.append(iconButton(key, label, action, disabled, index, primary, description, showLabel));
        };
        addAction("import", "Importar JSON", () => { importIndex = index; file.click(); }, busy || !ready,
            false, "Carrega um arquivo JSON como backup deste slot no app. Depois, use Aplicar no teclado para gravá-lo.");
        addAction("rename", "Renomear perfil", () => {
            editing = index;
            draft = entry.name || defaultName(index);
            render();
            find('[data-focus="name' + index + '"]')?.select();
        }, busy || !ready, false, "Altera o nome deste perfil na lista do app.");
        addAction("save", "Criar backup", () => run(async () => {
            const name = profileName(entry.name || defaultName(index));
            const device = keyboard();
            if (index !== slot() || !device?.isOnline) throw new Error("Ative este slot para salvar.");
            if (entry.needsRestore && !await ask("Substituir o backup importado pelos ajustes atuais do teclado? Para gravar o perfil importado, cancele e use Aplicar no teclado.")) return;
            if (keyboard() !== device || slot() !== index) throw new Error("O slot mudou antes da leitura.");
            const profile = slotData(currentSnapshot(), index, name);
            const lighting = device.deviceType.connect === "usb" ? await requestX98Lighting(device, index) : entry.profile?.lighting;
            if (keyboard() !== device || slot() !== index) throw new Error("O slot mudou durante a leitura.");
            save(index, { name, profile: safeProfile({ ...profile, reportRate: device.其他设置?.reportRate, lighting }) });
            status(device.deviceType.connect === "usb" ? "Backup salvo com o RGB atual." : lighting ? "Backup salvo com o RGB anterior. Use USB para atualizar a iluminação." : "Backup salvo. Conecte por USB para incluir o RGB atual.");
        }, "Criando backup…"), busy || !ready || offline, false,
            (offline ? "Ative este slot primeiro. " : "") + "Copia os ajustes atuais do teclado para o app e substitui o backup desta linha.", true);
        if (entry.profile) {
            const profile = entry.profile;
            addAction("export", "Baixar JSON", () => exportOne(profile, index), busy || !ready,
                false, "Baixa o backup deste slot como arquivo JSON com o nome do perfil.");
            addAction("publish", "Publicar na Comunidade", () => run(async () => {
                if (!app.currentUser) throw new Error("Entre na sua conta para publicar um perfil.");
                if (!await ask("Publicar “" + profile.name + "” na Comunidade da Attack Shark? Outros usuários poderão baixar os mapeamentos e ajustes magnéticos. O RGB fica no seu backup local.")) return;
                status("Publicando na Comunidade…");
                await publishX98Profile(profile);
                status("Perfil publicado. Para baixá-lo, abra Comunidade → Compartilhamento de configuração → Minhas ações.");
            }), busy || !ready, false, "Publica os mapeamentos e ajustes magnéticos para outros usuários. O RGB fica no backup local.");
            addAction("remove", "Remover backup", () => run(async () => {
                if (!await ask("Remover e arquivar o backup do slot " + (index + 1) + "? Os backups abaixo sobem uma posição. Use Aplicar no teclado para gravar os backups nas novas posições.")) return;
                saveCatalog(addToCatalog(catalog, [profile]));
                const updated = removeSlotBackup(slots, index);
                writeSlots(updated);
                slots = updated;
                editing = null;
                draft = undefined;
                status("Backup arquivado. Perfil 4 ficou disponível. Use Aplicar no teclado para gravar os backups nas novas posições.");
            }), busy || !ready, false, "Arquiva a cópia do app e sobe os backups da lista. A memória do teclado só muda ao aplicar um backup.");
            addAction("restore", "Aplicar no teclado", () => run(async () => {
                const device = keyboard();
                if (!device?.isOnline || slot() !== index) throw new Error("Ative este slot para aplicar o backup.");
                if (device.deviceType.connect !== "usb") throw new Error("Conecte o teclado por USB para aplicar o backup.");
                if (profile.lighting && profile.lighting.type !== "LightOff" &&
                    !device.deviceType.lightLayout?.types?.some(mode => mode.type === profile.lighting.type)) {
                    throw new Error("O efeito RGB é incompatível com o teclado conectado.");
                }
                if (!await ask("Aplicar o backup e substituir os ajustes deste slot" + (profile.lighting ? ", incluindo o RGB salvo?" : "?"))) return;
                if (keyboard() !== device || slot() !== index) throw new Error("O slot ativo mudou.");
                status("Gravando e conferindo o perfil no teclado…");
                await requestX98Restore(device, index, profile);
                if (profile.lighting) {
                    try { await requestX98Lighting(device, index, profile.lighting); }
                    catch (error) { throw new Error("Teclas e ajustes magnéticos restaurados. RGB: " + error.message); }
                }
                if (entry.needsRestore) save(index, { ...entry, needsRestore: false });
                status(profile.lighting ? "Perfil aplicado no teclado com RGB." : "Perfil aplicado no teclado.");
            }), busy || !ready || offline, true,
                (offline ? "Ative este slot primeiro. " : "") + "Via USB, grava este backup na memória do teclado e substitui os ajustes atuais do slot.", true);
        }
    }

    function renderSlotName(cell, index, entry) {
        if (editing !== index) {
            cell.textContent = entry.name || defaultName(index);
            return;
        }
        const input = document.createElement("input");
        input.type = "text";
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
            save(index, { ...entry, name, profile: entry.profile && safeProfile(entry.profile, name) });
            editing = null;
            status("Nome atualizado no app.");
        });
        input.onkeydown = event => {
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
        const focus = document.activeElement?.dataset?.focus;
        const body = find("tbody");
        const rows = document.createDocumentFragment();
        for (const index of indexes) {
            const entry = slots[index];
            const row = document.createElement("tr");
            rows.append(row);
            row.toggleAttribute("data-active", index === active);
            row.insertCell().textContent = String(index + 1);
            renderSlotName(row.insertCell(), index, entry);
            const state = row.insertCell();
            const label = document.createElement("span");
            label.textContent = index === active ? "Ativo" : entry.profile && !entry.needsRestore ? "Com backup" : entry.profile ? "" : "Sem backup";
            state.append(label);
            if (entry.needsRestore) {
                const pending = document.createElement("small");
                pending.className = "slot-pending";
                pending.textContent = "Pendente de aplicação";
                state.append(pending);
            }
            const actions = row.insertCell();
            actions.className = "slot-actions";
            if (index !== active) actions.append(button("Ativar", () => run(async () => {
                await activateSlot(index, active);
                active = index;
                status((entry.name || defaultName(index)) + " ativado.");
            }, "Trocando de perfil…"), busy || !ready || !connected));
            appendSlotActions(actions, index, entry);
        }
        body.replaceChildren(rows);
        find("[data-import]").disabled = busy || !ready;
        find("[data-export]").disabled = busy || !ready;
        communityToggle.disabled = busy || !ready;
        downloadedProfiles.disabled = busy || !downloads.length;
        destinations.disabled = busy || !downloads.length;
        find(".slot-community button[type=submit]").disabled = busy || !downloads.length;
        find("[data-catalog-export]").hidden = !catalog.length;
        find("[data-catalog-export]").disabled = busy || !ready;
        if (focus) find('[data-focus="' + focus + '"]')?.focus();
    }

    find("[data-cancel]").onclick = () => finish(false);
    find("[data-continue]").onclick = () => finish(true);
    confirmation.onkeydown = event => { if (event.key === "Escape") finish(false); };
    find("[data-community-close]").onclick = () => closeDownloads();
    communityToggle.onclick = () => {
        if (!community.hidden) { closeDownloads(); return; }
        void run(async () => {
            const db = paths.DBPATH;
            const items = await records.getAllItems(db.CONFIG_NEW, db.CONFIG_NEW_BUFFER);
            if (stopped) return;
            for (const item of items.sort((a, b) => b.create_at - a.create_at)) {
                if (!/^config(?::|$)/.test(item.screen_type)) continue;
                try {
                    const profile = catalogProfile(decodeProfileX98Record(item.data));
                    downloads.push({ profile, date: item.create_at });
                } catch { /* Ignore records for other devices or formats. */ }
            }
            downloadedProfiles.replaceChildren(...downloads.map(({ profile, date }, index) => {
                const timestamp = Number(date);
                const when = timestamp > 0 ? new Date(timestamp < 1e12 ? timestamp * 1000 : timestamp) : null;
                const suffix = when && Number.isFinite(+when) ? " (" + when.toLocaleDateString("pt-BR") + ")" : "";
                return new Option(profile.name + suffix, String(index));
            }));
            if (!downloads.length) downloadedProfiles.add(new Option("Nenhuma configuração compatível baixada", ""));
            destinations.replaceChildren(...indexes.map(index => new Option(
                (index + 1) + " · " + (slots[index].name || defaultName(index)), String(index))));
            destinations.selectedIndex = indexes.includes(active) ? active : 0;
            community.hidden = false;
            communityToggle.setAttribute("aria-expanded", "true");
            status("");
        }, "Lendo configurações baixadas…");
    };
    community.onsubmit = event => {
        event.preventDefault();
        const entry = downloads[Number(downloadedProfiles.value)];
        const index = Number(destinations.value);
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
                if (data.format !== libraryFormat) throw new Error("Para importar um perfil individual, use Importar JSON no slot de destino.");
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
                status("Backup importado no app. Ative cada slot desejado e use Aplicar no teclado para gravá-lo.");
            }
        });
    };

    const sync = ({ detail }) => {
        if (detail.device !== keyboard() || active === detail.index) return;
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
