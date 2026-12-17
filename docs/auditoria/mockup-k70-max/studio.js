"use strict";

// Visual sandbox. The prototype holds fictional data in memory.
const glyphs = {
  pulse: "M2 12h5l3-7 4 14 3-7h5", map: "M4 7h16M4 17h16m-10-7-3 2 3 2m4-4 3 2-3 2",
  light: "M12 2v4m0 12v4M2 12h4m12 0h4M5 5l3 3m8 8 3 3m0-14-3 3m-8 8-3 3",
  macro: "M3 6h4v4H3zM10 10h4v4h-4zM17 14h4v4h-4zM7 8h5v2m2 2h5v2",
  speed: "M4 19a9 9 0 1 1 16 0H4Zm8-4 4-5", memory: "M6 6h12v12H6zM9 9h6v6H9zM9 3v3m6-3v3M9 18v3m6-3v3M3 9h3m-3 6h3m12-6h3m-3 6h3",
  users: "M16 20v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2m16 0v-2a4 4 0 0 0-3-4M14 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0Zm3-4a4 4 0 0 1 0 8",
  tune: "M4 6h16M4 12h16M4 18h16M8 4v4m8 2v4m-5 2v4",
  plus: "M12 5v14M5 12h14", play: "m8 4 12 8-12 8V4Z", check: "m5 12 4 4L19 6",
  file: "M6 3h8l4 4v14H6zM14 3v5h4M9 12h6m-6 4h6", arrow: "M4 12h15m-6-6 6 6-6 6",
};
const icon = name => `<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.65" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${glyphs[name]}"/></svg>`;
const menus = [
  ["acionamento", "Acionamento", "pulse"], ["mapeamento", "Mapeamento", "map"], ["rgb", "Iluminação RGB", "light"],
  ["macros", "Macros", "macro"], ["desempenho", "Desempenho", "speed"], ["memoria", "Memória", "memory"],
  ["comunidade", "Comunidade", "users"], ["configuracoes", "Configurações", "tune"],
];

// Key positions describe the X98 HE layout. No key identifiers or device APIs are needed.
const geometry = [
  "Esc .65 F1 F2 F3 F4 .65 F5 F6 F7 F8 .65 F9 F10 F11 F12 .2 Del .2 Ins Prt Scr Paus",
  "~ 1 2 3 4 5 6 7 8 9 0 - = Backspace:2 .2 Home .2 Num / * −",
  "Tab:1.5 Q W E R T Y U I O P [ ] \\:1.5 .2 PgUp .2 7 8 9 +:1:2",
  "Caps:1.75 A S D F G H J K L ; ’ Enter:2.25 .2 PgDn .2 4 5 6",
  "Shift:2.25 Z X C V B N M , . / Shift:1.75 .2 ↑ 1.2 1 2 3 Ent:1:2",
  "Ctrl:1.25 Win:1.25 Alt:1.25 Space:6.25 Alt Fn Ctrl .2 ← ↓ → .2 0:2 .",
];
const keys = geometry.flatMap((line, row) => {
  let x = 0;
  return line.split(" ").flatMap(token => {
    if (/^(?:\d*)\.\d+$/.test(token)) { x += Number(token) * 40; return []; }
    const [name, width = 1, height = 1] = token.split(":");
    const key = { id: row + "-" + x, row, name, x, y: row * 38 + (row ? 7 : 0), w: Number(width) * 40 - 4, h: Number(height) * 38 - 5 };
    x += Number(width) * 40;
    return [key];
  });
});
const groups = {
  movement: keys.filter(key => ["W", "A", "S", "D"].includes(key.name)),
  arrows: keys.filter(key => ["↑", "↓", "←", "→"].includes(key.name)),
  all: keys,
  none: [],
};
const selectionFor = group => new Set(group.map(key => key.id));
const initial = key => {
  const movement = groups.movement.includes(key);
  return { depth: movement ? 1.8 : 2, reset: movement ? 1.65 : 1.8, rt: movement, press: .2,
    release: ["S", "D"].includes(key.name) ? .3 : .2, base: "Padrão da tecla", fn: "Padrão da tecla", paint: "" };
};
const presets = [
  { name: "Movimento", color: "move", values: { depth: 1.8, reset: 1.65, rt: true, press: .2, release: .25 } },
  { name: "Equilibrado", color: "balance", values: { depth: 2, reset: 1.8, rt: false, press: .2, release: .2 } },
  { name: "Digitação", color: "type", values: { depth: 3, reset: 2.7, rt: false, press: .2, release: .2 } },
];
const slots = [
  { name: "Competitivo", description: "Cópia no PC" }, { name: "Trabalho", description: "Cópia no PC" },
  { name: "Partida casual", description: "Cópia no PC" }, { name: "Slot 4", description: "Sem cópia no PC" },
];
const imports = {
  favorites: { name: "Movimento leve", source: "Favorito · Studio Demo", scope: ["map", "he"],
    details: { map: "1 atribuição na camada Base", he: "Atuação e RT em 4 teclas" } },
  public: { name: "FPS equilibrado", source: "Minha publicação de exemplo", scope: ["map", "he", "rgb"],
    details: { map: "2 atribuições na camada Fn", he: "Atuação e RT em 4 teclas", rgb: "Efeito e parâmetros de iluminação" } },
  file: { name: "Perfil X98 HE.json", source: "Arquivo de demonstração", scope: ["he", "rgb"],
    details: { he: "Atuação em 2 teclas", rgb: "Efeito e parâmetros de iluminação" } },
};
const history = [{ name: "Trabalho · antes do ajuste", source: "Histórico do slot 2", scope: ["map", "he", "rgb"] }];
const copies = [{ name: "Competitivo", source: "Cópia no PC", scope: ["map", "he", "rgb"] }];
const fmt = new Intl.NumberFormat("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const model = {
  profile: "Competitivo", selection: selectionFor(groups.movement), pivot: groups.movement[0].id,
  changes: new Map(), multi: false, preset: 0, split: true, layer: "base", color: "#7bc1e9",
  activeSlot: 1, selectedSlot: 1, memory: "slots", status: "normal", source: "favorites",
  test: false, lastKey: "", keyDown: 0, keyUp: 0, review: null, localOnly: false, receiptName: "",
};
const drafts = new Map([[model.profile, model.changes]]);
const workspace = document.querySelector("#workspace");
const menu = document.querySelector("#navigation");
const modal = document.querySelector("#dialog");
const scenario = document.querySelector("#scenario");
let returnFocus;

function selection() { return keys.filter(key => model.selection.has(key.id)); }
function value(key, field) { return model.changes.get(key.id)?.[field] ?? initial(key)[field]; }
function common(field) {
  const values = new Set(selection().map(key => value(key, field)));
  return values.size === 1 ? values.values().next().value : null;
}
function isBlocked() { return ["offline", "partial"].includes(model.status); }
function announce(message) { document.querySelector("#live").textContent = message; }
function route() { return menus.find(([id]) => location.hash === "#" + id)?.[0] ?? "acionamento"; }
function btn(label, cmd, id = "", classes = "", symbol = "", disabled = false) {
  return `<button type="button" class="action ${classes}" data-cmd="${cmd}" data-id="${id}" data-focus="${cmd + id}" ${disabled ? "disabled" : ""}>${symbol ? icon(symbol) : ""}${label}</button>`;
}
function chip(label, cmd, id, pressed) {
  return `<button type="button" class="pill" data-cmd="${cmd}" data-id="${id}" data-focus="${cmd + id}" aria-pressed="${pressed}">${label}</button>`;
}
function title(name, info, extra = "") {
  return `<header class="topline"><div><h1 tabindex="-1">${name}</h1><p>${info}</p></div>${extra}</header>`;
}

function notice() {
  if (model.status === "offline") return `<div class="notice warning row"><strong>Teclado desconectado · você ainda pode guardar uma cópia no PC.</strong>${btn("Simular conexão", "status", "normal")}</div>`;
  if (model.status === "partial") return `<div class="notice failure row"><strong>Gravação parcial · confira o slot para liberar outra aplicação.</strong>${btn("Conferir leitura", "verify")}</div>`;
  if (model.status === "confirmed") return `<div class="notice success row"><strong>Gravação confirmada por leitura simulada.</strong>${btn("Ver comprovante", "receipt", "", "ghost", "file")}</div>`;
  return "";
}

function keyboard(mode) {
  const selected = selection().map(key => key.name);
  const same = group => groups[group].length === model.selection.size && groups[group].every(key => model.selection.has(key.id));
  return `<section class="panel stage" aria-label="Mapa de teclas">
    <div class="stage-head"><strong>Mapa do teclado</strong><div class="toolbar" role="group" aria-label="Seleção de teclas">
      ${chip("WASD", "group", "movement", same("movement"))}${chip("Setas", "group", "arrows", same("arrows"))}${chip("Todas", "group", "all", same("all"))}
      ${chip("Múltipla", "multi", "", model.multi)}${btn("Limpar", "group", "none", "ghost")}
    </div></div>
    <div class="keyboard-scroll"><div class="deck"><div class="key-grid" role="group" aria-label="Teclas do X98 HE" aria-describedby="map-help">
      ${keys.map(key => {
        const pressed = model.selection.has(key.id);
        const paint = mode === "rgb" && value(key, "paint");
        const geometryStyle = `--x:${key.x / 8.42}%;--y:${key.y / 2.35}%;--w:${key.w / 8.42}%;--h:${key.h / 2.35}%;--paint:${paint || "transparent"}`;
        return `<button class="key${paint ? " painted" : ""}${model.changes.has(key.id) ? " is-changed" : ""}" type="button" tabindex="${model.pivot === key.id ? "0" : "-1"}" data-cmd="key" data-id="${key.id}" data-focus="key${key.id}" aria-label="Tecla ${key.name}" aria-pressed="${pressed}" style="${geometryStyle}">${key.name}${mode === "acionamento" && pressed ? "<em>" + fmt.format(value(key, "depth")) + "</em>" : ""}</button>`;
      }).join("")}
    </div><div class="deck-sign" aria-hidden="true"><span>X98 HE</span><i></i><i></i><i></i></div></div></div>
    <div class="stage-foot"><span><b>${selected.length} ${selected.length === 1 ? "tecla selecionada" : "teclas selecionadas"}</b>${selected.length > 0 && selected.length <= 8 ? " · " + selected.join(" ") : ""}</span><span id="map-help">Setas movem o foco · Espaço seleciona</span></div>
  </section>`;
}

function numberField(label, id, min, max, amount = common(id)) {
  return `<div class="measure"><label for="${id}">${label}</label><span class="numeric"><input id="${id}" type="number" name="${id}" min="${min}" max="${max}" step="0.05" ${amount === null ? 'placeholder="Misto…"' : `value="${amount.toFixed(2)}"`} autocomplete="off" inputmode="decimal" data-field="${id}" data-focus="${id}"><span>mm</span></span></div>`;
}

function presetPanel() {
  return `<section class="panel module"><div class="module-head"><h2>Presets de atuação</h2></div>
    <ul class="preset-list">${presets.map((preset, index) => `<li><button class="preset-button" type="button" data-cmd="preset" data-id="${index}" data-focus="preset${index}" aria-pressed="${model.preset === index}"><i class="preset-dot ${preset.color}" aria-hidden="true"></i><span><strong>${preset.name}</strong><small>${preset.values.depth === undefined ? "Valores comuns" : fmt.format(preset.values.depth) + " mm"}${preset.values.rt === true ? " · Rapid Trigger" : ""}</small></span></button></li>`).join("")}</ul>
    <div class="actions">${btn("Usar na seleção", "apply-preset", "", "", "", !model.selection.size)}${btn("Novo preset", "new-preset", "", "ghost", "plus", !model.selection.size)}</div>
  </section>`;
}

function travelPanel() {
  const travel = common("depth"), reset = common("reset");
  return `<section class="panel module"><div class="module-head"><h2>Curso da tecla</h2></div>
    ${model.selection.size ? `${numberField("Acionamento", "depth", .1, 4)}
    ${travel === null ? "" : `<input class="range" type="range" name="depth-range" id="depth-range" data-field="depth" data-focus="depth-range" min="0.1" max="4" step="0.05" value="${travel}" aria-label="Profundidade de acionamento em milímetros">`}
    ${numberField("Soltura fixa", "reset", .1, 4)}
    <div class="diagram" aria-hidden="true"><div class="cutaway"><i></i><i></i><i></i></div><div class="scale"><span>0 mm</span><span>4 mm</span>
    ${travel === null ? "" : `<b class="pin" style="--travel:${travel*25}%">A</b>`}${reset === null ? "" : `<b class="pin release" style="--travel:${reset*25}%">S</b>`}</div></div>
    <p class="diagram-label">A · Acionamento &nbsp; S · Soltura fixa</p>` : '<p>Selecione uma ou mais teclas no mapa.</p>'}</section>`;
}

function rapidPanel() {
  const mode = common("rt"), sensitivity = common("press") === common("release") ? common("press") : null;
  const mixed = model.split ? common("press") === null || common("release") === null : sensitivity === null;
  return `<section class="panel module"><div class="module-head"><h2>Rapid Trigger</h2>
    ${model.selection.size ? `<label class="toggle"><small>${mode === null ? "Misto" : mode ? "Ativo" : "Desativado"}</small><input id="rt" name="rt" type="checkbox" data-focus="rt" aria-label="Ativar Rapid Trigger" ${mode ? "checked" : ""}></label>` : ""}</div>
    ${!model.selection.size ? "<p>Selecione teclas no mapa.</p>" : mode === false ? "<p>Ative para ajustar a sensibilidade da seleção.</p>" : `
    <label class="toggle">Separar pressão e soltura<input id="split" name="split" type="checkbox" data-focus="split" ${model.split ? "checked" : ""}></label>
    ${model.split ? numberField("Pressão", "press", .05, 2) + numberField("Soltura", "release", .05, 2) : numberField("Sensibilidade", "sensitivity", .05, 2, sensitivity)}
    ${mixed ? '<p class="mixed">Valores mistos. Só o campo ajustado muda.</p>' : ""}
    <p class="hint">A sensibilidade determina quanto a tecla precisa se mover antes de registrar outra pressão ou soltura.</p>`}</section>`;
}

function testPanel() {
  return `<div class="panel test row"><div class="row">${icon("pulse")}<strong>Teste de teclas</strong><small class="muted">Eventos da página</small></div><div class="row">
    ${model.test ? `<div class="test-zone" id="test-zone" tabindex="0" aria-label="Área de teste de teclas">${testText()}</div>${btn("Simular W", "sample")}` : ""}${btn(model.test ? "Encerrar" : "Iniciar teste", "test", "", "ghost", "play")}</div></div>`;
}

function footer() {
  const count = model.changes.size;
  return `<div class="footer"><div><strong>${count ? count + (count === 1 ? " tecla alterada" : " teclas alteradas") : "Nenhum ajuste pendente"}</strong> <small>· ${model.profile}</small></div>
    <div class="actions">${count ? btn("Descartar", "discard", "", "ghost") : ""}${btn("Guardar no PC", "save", "", "", "file")}${btn("Revisar aplicação", "apply", "", "main", "arrow", !count || isBlocked())}</div></div>`;
}

function magnetic() {
  return title("Acionamento", "Atuação, ponto de soltura e Rapid Trigger por tecla.") + notice() + keyboard("acionamento") +
    `<div class="bench">${presetPanel()}${travelPanel()}${rapidPanel()}</div>` + testPanel() + footer();
}

function assign() {
  const assigned = common(model.layer);
  const options = ["Padrão da tecla", "Esc", "F12", "Reproduzir / pausar", ...(assigned === null ? ["Vários valores"] : [])];
  return title("Mapeamento", "Selecione teclas e edite suas atribuições por camada.") + notice() + `<div class="subgrid">${keyboard("mapeamento")}
    <section class="panel module"><div class="module-head"><h2>Camada e ação</h2></div><div class="actions">
    ${chip("Base", "layer", "base", model.layer === "base")}${chip("Fn", "layer", "fn", model.layer === "fn")}</div>
    <div class="options">${model.selection.size ? `<label for="assignment">Atribuição</label><br><select id="assignment" name="assignment" data-focus="assignment">${options.map(item => `<option ${item === (assigned ?? "Vários valores") ? "selected" : ""}>${item}</option>`).join("")}</select>` : "<p>Selecione as teclas para editar.</p>"}</div></section>
  </div>` + footer();
}

function lighting() {
  const swatches = [["#7bc1e9", "Azul"], ["#8bd6bb", "Verde"], ["#eac684", "Âmbar"], ["#e999b6", "Rosa"]];
  return title("Iluminação RGB", "Pinte a seleção e revise a prévia antes de aplicar.") + notice() + `<div class="subgrid">${keyboard("rgb")}
    <section class="panel module"><div class="module-head"><h2>Pintura por tecla</h2></div><div class="actions">
    ${swatches.map(([hex, label]) => `<button class="swatch" type="button" aria-label="${label}" aria-pressed="${model.color === hex}" data-cmd="color" data-id="${hex}" data-focus="color${hex}" style="--color:${hex}"></button>`).join("")}</div>
    <div class="actions options">${btn("Pintar seleção", "paint", "", "main", "", !model.selection.size)}${btn("Remover cor", "clear-paint", "", "ghost", "", !model.selection.size)}</div></section>
  </div>` + footer();
}

function entries(list, cmd, action) {
  return `<ul class="list">${list.map((item, index) => `<li><div><strong>${item.name}</strong><small>${item.source}</small></div>${btn(action, cmd, index)}</li>`).join("")}</ul>`;
}

function memory() {
  const index = model.selectedSlot, slot = slots[index];
  const sections = [["slots", "Slots do teclado"], ["copies", "Cópias no PC"], ["history", "Histórico"]];
  return title("Memória do teclado", "Quatro slots, cópias locais e histórico.", btn("Importar perfil", "import", "", "main", "file")) + notice() +
    `<div class="memory-tabs" role="group" aria-label="Biblioteca">${sections.map(([id, label]) => chip(label, "memory", id, model.memory === id)).join("")}</div>
    ${model.memory === "slots" ? `<div class="stack"><div class="slots" role="group" aria-label="Slots físicos">${slots.map((item, i) => `
      <button type="button" class="slot" data-cmd="slot" data-id="${i}" data-focus="slot${i}" aria-pressed="${i === index}"><span>Slot 0${i + 1}${i === model.activeSlot && model.status !== "offline" ? " · em uso" : ""}</span><strong>${item.name}</strong><small>${item.description}</small></button>`).join("")}</div>
      <section class="panel module"><div class="module-head"><h2>${slot.name}</h2></div><div class="actions">
      ${btn("Guardar no PC", "save-slot", "", "", "file")}${index === model.activeSlot ? btn("Aplicar no teclado", "apply-slot", "", "main", "arrow", isBlocked()) : btn("Ativar slot", "activate", "", "main", "", isBlocked())}
      ${btn("Restaurar padrões do slot", "reset-slot", "", "ghost", "", index !== model.activeSlot || isBlocked())}</div></section></div>` :
      `<section class="panel module"><h2>${model.memory === "copies" ? "Cópias locais" : "Versões anteriores"}</h2>${model.memory === "copies" ? entries(copies, "copy", "Revisar cópia") : entries(history, "history", "Restaurar versão")}</section>`}`;
}

function community() {
  return title("Comunidade", "Perfis de exemplo compatíveis com o X98 HE.", btn("Importar perfil", "import", "", "main", "file")) + notice() +
    `<div class="subgrid">${["favorites", "public"].map(source => `<section class="panel module"><h2>${source === "favorites" ? "Favoritos" : "Minhas publicações"}</h2><ul class="list"><li><div><strong>${imports[source].name}</strong><small>${imports[source].source}</small></div>${btn("Usar perfil", "import", source)}</li></ul></section>`).join("")}</div>`;
}

function reserved(kind) {
  const info = {
    macros: ["Macros", "Sequência, intervalos, repetição e associação à Base ou Fn.", "Editor OEM preservado", "A gravação e a reprodução de macros serão mantidas pelo editor atual até validar a migração."],
    desempenho: ["Desempenho", "Comunicação USB e opções magnéticas.", "Taxa configurada · não confirmada", "Zona morta, estabilização, modos avançados, calibração e troca de switch dependem da compatibilidade do firmware."],
    configuracoes: ["Configurações", "Dispositivo, dados locais e manutenção.", "Ferramentas do dispositivo", "Diagnóstico USB, kit de backup, atalhos Fn, conta, preferências e recuperação permanecem no inventário de migração."],
  }[kind];
  return title(info[0], info[1]) + notice() +
    `<section class="panel module"><h2>${info[2]}</h2><p class="options">${info[3]}</p><div class="actions options"><a class="action" href="#memoria">Abrir memória</a><a class="action ghost" href="#acionamento">Abrir acionamento</a></div></section>`;
}

const screens = { acionamento: magnetic, mapeamento: assign, rgb: lighting, memoria: memory, comunidade: community };
function refresh(preserve = true) {
  const focus = preserve ? document.activeElement?.dataset.focus : null;
  const page = route();
  menu.querySelectorAll("a").forEach(link => {
    if (link.hash === "#" + page) link.setAttribute("aria-current", "page");
    else link.removeAttribute("aria-current");
  });
  document.querySelector("#active-slot").innerHTML = model.status === "offline" ? '<span class="slot-context">Indisponível</span>' :
    `<span class="slot-context"><b>${model.activeSlot + 1}</b><strong>${slots[model.activeSlot].name}</strong></span>`;
  workspace.innerHTML = screens[page] ? screens[page]() : reserved(page);
  const rapid = workspace.querySelector("#rt");
  if (rapid) rapid.indeterminate = common("rt") === null;
  if (focus) workspace.querySelector(`[data-focus="${CSS.escape(focus)}"]`)?.focus({ preventScroll: true });
}

function update(fields) {
  for (const key of selection()) {
    const edits = { ...model.changes.get(key.id) };
    for (const [field, current] of Object.entries(fields)) {
      if (current === initial(key)[field]) delete edits[field];
      else edits[field] = current;
    }
    if (Object.keys(edits).length) model.changes.set(key.id, edits);
    else model.changes.delete(key.id);
  }
  refresh();
  announce("Rascunho atualizado.");
}

function openDialog(name, intro, content, actions) {
  const focus = modal.open ? document.activeElement?.dataset.focus : null;
  if (!modal.open) returnFocus = document.activeElement;
  modal.innerHTML = `<div class="dialog-top"><h2 id="dialog-title" tabindex="-1">${name}</h2><p>${intro}</p></div><div class="dialog-body">${content}</div><div class="dialog-bottom">${actions}</div>`;
  if (!modal.open) modal.showModal();
  (focus && modal.querySelector(`[data-focus="${CSS.escape(focus)}"]`) || modal.querySelector("#dialog-title")).focus();
}

function scope() {
  const fields = new Set([...model.changes.values()].flatMap(Object.keys));
  return [...(fields.has("base") || fields.has("fn") ? ["map"] : []), ...(["depth", "reset", "rt", "press", "release"].some(field => fields.has(field)) ? ["he"] : []), ...(fields.has("paint") ? ["rgb"] : [])];
}

function showReview() {
  const item = model.review === "import" ? imports[model.source] : model.review;
  const labels = [["map", "Mapeamento"], ["he", "Atuação e Rapid Trigger"], ["rgb", "Iluminação RGB"], ["macro", "Macros"]];
  const importing = model.review === "import";
  const sources = importing ? `<div class="source-area"><h3>Origem</h3><div class="actions">
  ${chip("Favoritos", "source", "favorites", model.source === "favorites")}${chip("Publicações", "source", "public", model.source === "public")}${chip("Arquivo", "source", "file", model.source === "file")}</div><p class="source-name">${item.name}</p><small class="muted">Compatível com X98 HE</small></div>` : "";
  openDialog(importing ? "Revisar importação" : "Revisar aplicação", item.name + " · " + item.source,
    `<div class="${importing ? "import-layout" : ""}">${sources}<section class="review-area"><h3>Destino e cobertura</h3>
    <label for="destination">Destino</label><select id="destination" name="destination" data-focus="destination"><option value="slot" ${model.localOnly ? "" : "selected"} ${isBlocked() ? "disabled" : ""}>Slot ${model.activeSlot + 1} · ${slots[model.activeSlot].name}</option><option value="local" ${model.localOnly ? "selected" : ""}>Guardar no PC</option></select>
    <ul class="list coverage">${labels.map(([id, label]) => `<li><div><strong>${label}</strong><small>${item.scope.includes(id) ? item.details?.[id] ?? "Incluído nesta revisão" : "Preservado no destino"}</small></div></li>`).join("")}</ul></section></div>`,
    btn("Cancelar", "close", "", "ghost") + (!model.localOnly ? btn("Simular falha", "write", "partial") : "") +
    btn(model.localOnly ? "Guardar cópia" : "Confirmar gravação simulada", "write", "confirmed", "main"));
}

function review(item) {
  model.review = item;
  model.localOnly = isBlocked();
  showReview();
}

function saveCopy(name, fields) {
  if (!copies.some(item => item.name === name)) copies.push({ name, source: "Cópia criada nesta demonstração", scope: fields });
  announce("Cópia guardada nesta demonstração.");
  openDialog("Cópia guardada no PC", name, "<p>A cópia está na área Memória → Cópias no PC durante esta sessão.</p>",
    btn("Fechar", "close", "", "main"));
}

function setStatus(value) {
  model.status = value;
  if (value === "pending") for (const key of groups.movement) model.changes.set(key.id, { depth: 1.6 });
  scenario.value = value;
  refresh();
}

function testText() {
  return model.lastKey ? model.lastKey + " · " + model.keyDown + (model.keyDown === 1 ? " pressão" : " pressões") + " / " + model.keyUp + (model.keyUp === 1 ? " soltura" : " solturas") : "Pressione uma tecla";
}

const actions = {
  group(id) {
    model.selection = selectionFor(groups[id]);
    if (groups[id].length) model.pivot = groups[id][0].id;
    refresh();
  },
  key(id, event) {
    model.pivot = id;
    if (model.multi || event.shiftKey || event.ctrlKey) {
      if (model.selection.has(id)) model.selection.delete(id);
      else model.selection.add(id);
    } else model.selection = new Set([id]);
    refresh();
  },
  multi() { model.multi = !model.multi; refresh(); },
  preset(id) { model.preset = Number(id); refresh(); },
  "apply-preset"() { update(presets[model.preset].values); },
  "new-preset"() {
    const fields = Object.keys(presets[0].values);
    const values = Object.fromEntries(fields.map(field => [field, common(field)]).filter(([, field]) => field !== null));
    if (!Object.keys(values).length) { announce("Escolha uma tecla ou defina um valor comum."); return; }
    presets.push({ name: "Personalizado " + (presets.length - 2), color: "move", values });
    model.preset = presets.length - 1;
    refresh();
    announce("Preset de exemplo criado.");
  },
  test() { model.test = !model.test; refresh(); document.querySelector("#test-zone")?.focus(); },
  sample() { model.lastKey = "W"; model.keyDown++; model.keyUp++; document.querySelector("#test-zone").textContent = testText(); },
  discard() {
    openDialog("Descartar rascunho", model.profile, "<p>Os ajustes pendentes serão removidos desta sessão.</p>", btn("Cancelar", "close", "", "ghost") + btn("Descartar ajustes", "clear", "", "main"));
  },
  clear() { model.changes.clear(); modal.close(); refresh(); },
  layer(id) { model.layer = id; refresh(); },
  color(id) { model.color = id; refresh(); },
  paint() { update({ paint: model.color }); },
  "clear-paint"() { update({ paint: "" }); },
  slot(id) { model.selectedSlot = Number(id); refresh(); },
  memory(id) { model.memory = id; refresh(); },
  activate() {
    openDialog("Ativar slot", slots[model.selectedSlot].name, "<p>O perfil em edição continua aberto.</p>", btn("Cancelar", "close", "", "ghost") + btn("Ativar slot", "confirm-slot", "", "main"));
  },
  "confirm-slot"() { if (!isBlocked()) model.activeSlot = model.selectedSlot; modal.close(); refresh(); },
  save() { saveCopy(model.profile, scope().length ? scope() : ["map", "he"]); },
  "save-slot"() { saveCopy(slots[model.selectedSlot].name, ["map", "he", "rgb"]); },
  apply() { if (!isBlocked()) review({ name: model.profile, source: "Rascunho", scope: scope() }); },
  "apply-slot"() { if (!isBlocked()) review({ name: slots[model.selectedSlot].name, source: "Cópia local", scope: ["map", "he"] }); },
  "reset-slot"() { if (!isBlocked()) review({ name: "Padrões do slot " + (model.activeSlot + 1), source: "Demonstração · RGB preservado", scope: ["map", "he"] }); },
  copy(id) { review(copies[id]); },
  history(id) { review(history[id]); },
  import(id) { if (id) model.source = id; review("import"); },
  source(id) { model.source = id; showReview(); },
  status: setStatus,
  write(id) {
    const item = model.review === "import" ? imports[model.source] : model.review;
    if (model.localOnly) { saveCopy(item.name, item.scope); return; }
    if (isBlocked()) return;
    model.receiptName = item.name;
    if (id === "confirmed" && item.source === "Rascunho") model.changes.clear();
    modal.close();
    setStatus(id);
    workspace.querySelector(".notice button")?.focus();
  },
  verify() {
    openDialog("Conferir leitura do slot", "Simulação de recuperação", "<p>Uma leitura divergente mantém o bloqueio. Uma leitura correspondente libera a próxima aplicação.</p>",
      btn("Leitura divergente", "compare", "partial") + btn("Leitura correspondente", "compare", "confirmed", "main"));
  },
  compare(id) { modal.close(); setStatus(id); workspace.querySelector(".notice button")?.focus(); },
  receipt() { openDialog("Comprovante simulado", model.receiptName || slots[model.activeSlot].name, "<p>A leitura de exemplo corresponde ao resultado esperado no slot.</p>", btn("Fechar", "close", "", "main", "check")); },
  close() { modal.close(); },
};

document.addEventListener("click", event => {
  const control = event.target.closest("[data-cmd]");
  if (control && !control.disabled) actions[control.dataset.cmd]?.(control.dataset.id, event);
});
document.querySelector(".skip").addEventListener("click", event => { event.preventDefault(); workspace.focus(); });
document.addEventListener("change", event => {
  const input = event.target;
  if (input === scenario) setStatus(input.value);
  else if (input.id === "profile") {
    model.profile = input.value;
    if (!drafts.has(input.value)) drafts.set(input.value, new Map());
    model.changes = drafts.get(input.value);
    refresh();
  }
  else if (input.id === "split") { model.split = input.checked; refresh(); }
  else if (input.id === "rt") update({ rt: input.checked });
  else if (input.id === "assignment" && input.value !== "Vários valores") update({ [model.layer]: input.value });
  else if (input.id === "destination") { model.localOnly = input.value === "local"; showReview(); }
  else if (input.dataset.field && input.value && input.validity.valid) {
    const field = input.dataset.field;
    update(field === "sensitivity" ? { press: input.valueAsNumber, release: input.valueAsNumber } : { [field]: input.valueAsNumber });
  }
});
workspace.addEventListener("input", event => {
  if (event.target.id === "depth-range") document.querySelector("#depth").value = event.target.value;
});
workspace.addEventListener("keydown", event => {
  if (event.target.id === "test-zone" && event.key !== "Tab" && !event.repeat) {
    if (event.key === " " || event.key.startsWith("Arrow")) event.preventDefault();
    model.lastKey = event.key === " " ? "Espaço" : event.key.toUpperCase();
    model.keyDown++;
    event.target.textContent = testText();
    return;
  }
  const which = event.target.dataset.id;
  if (event.target.dataset.cmd !== "key" || !event.key.startsWith("Arrow")) return;
  event.preventDefault();
  const key = keys.find(candidate => candidate.id === which);
  const sameRow = keys.filter(candidate => candidate.row === key.row);
  const direction = event.key === "ArrowLeft" || event.key === "ArrowUp" ? -1 : 1;
  const next = ["ArrowLeft", "ArrowRight"].includes(event.key) ? sameRow[sameRow.indexOf(key) + direction] :
    keys.filter(candidate => candidate.row === key.row + direction).sort((a, b) => Math.abs(a.x - key.x) - Math.abs(b.x - key.x))[0];
  if (!next) return;
  model.pivot = next.id;
  const target = workspace.querySelector(`[data-focus="key${CSS.escape(next.id)}"]`);
  event.target.tabIndex = -1;
  target.tabIndex = 0;
  target.focus();
});
workspace.addEventListener("keyup", event => {
  if (event.target.id === "test-zone" && event.key !== "Tab") { model.keyUp++; event.target.textContent = testText(); }
});
modal.addEventListener("close", () => {
  if (returnFocus?.isConnected) returnFocus.focus();
});
window.addEventListener("hashchange", () => {
  refresh(false);
  workspace.querySelector("h1")?.focus();
});
menu.innerHTML = menus.map(([id, name, image]) => `<a href="#${id}">${icon(image)}${name}</a>`).join("");
refresh(false);
