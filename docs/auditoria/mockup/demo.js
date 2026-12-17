"use strict";

// Local UI fixtures. All changes live in this page's memory.
const icons = {
  mark: "M3 5h8L6 12l5 7H3l5-7-5-7Zm18 0h-8l5 7-5 7h8l-5-7 5-7Z",
  keyboard: "M3 6h18v12H3zM6 9h1m3 0h1m3 0h1m3 0h1M6 12h1m3 0h1m3 0h1m3 0h1M7 15h10",
  library: "M3 5h5v14H3zM10 3h4v16h-4zM16 5l4-1 3 14-4 1z",
  community: "M16 20v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2m16 0v-2a4 4 0 0 0-3-4M14 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0Zm3-4a4 4 0 0 1 0 8",
  settings: "M4 6h16M4 12h16M4 18h16M8 4v4m8 2v4m-5 2v4",
  sun: "M16 12a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19m0-14-1.5 1.5m-11 11L5 19",
  moon: "M21 13.4A9 9 0 1 1 10.6 3 7 7 0 0 0 21 13.4Z",
  cable: "M8 3v5m8-5v5M6 8h12v3a6 6 0 0 1-6 6v4m0-4a6 6 0 0 1-6-6V8Z",
  pulse: "M2 12h5l3-7 4 14 3-7h5",
  map: "M4 6h6m4 0h6M4 18h6m4 0h6M5 10l3-2m-3 2 3 2m11 2-3 2m3-2-3-2",
  light: "M12 2v4m0 12v4M2 12h4m12 0h4M5 5l3 3m8 8 3 3m0-14-3 3m-8 8-3 3",
  info: "M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0ZM12 11v6m0-10v.2",
  check: "m5 12 4 4L19 6",
  alert: "M12 3 2 21h20L12 3Zm0 7v4m0 3v.2",
  arrow: "M4 12h15m-6-6 6 6-6 6",
  download: "M12 3v12m-4-4 4 4 4-4M4 15v5h16v-5",
  file: "M6 3h8l4 4v14H6zM14 3v5h4M9 12h6m-6 4h6",
  save: "M5 3h12l3 3v15H4V3h1Zm3 0v6h8V3M7 21v-8h10v8",
  history: "M3 12a9 9 0 1 1 2.6 6.4M3 5v7h7m2-5v5l3 2",
  close: "m6 6 12 12M18 6 6 18",
  play: "m8 4 12 8-12 8V4Z",
  star: "m12 3 2.7 5.7L21 9.6l-4.5 4.4 1.1 6.2-5.6-3-5.6 3 1.1-6.2L3 9.6l6.3-.9L12 3Z",
};

function icon(name) {
  return `<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.65" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${icons[name]}"></path></svg>`;
}

const keyboardRows = [
  "Esc .65 F1 F2 F3 F4 .65 F5 F6 F7 F8 .65 F9 F10 F11 F12 .2 Del .2 Ins Prt Scr Paus",
  "~ 1 2 3 4 5 6 7 8 9 0 - = Backspace:2 .2 Home .2 Num / * −",
  "Tab:1.5 Q W E R T Y U I O P [ ] \\:1.5 .2 PgUp .2 7 8 9 +:1:2",
  "Caps:1.75 A S D F G H J K L ; ’ Enter:2.25 .2 PgDn .2 4 5 6",
  "Shift:2.25 Z X C V B N M , . / Shift:1.75 .2 ↑ 1.2 1 2 3 Ent:1:2",
  "Ctrl:1.25 Win:1.25 Alt:1.25 Space:6.25 Alt Fn Ctrl .2 ← ↓ → .2 0:2 .",
];

const keys = keyboardRows.flatMap((line, row) => {
  let position = 0;
  return line.split(" ").flatMap((token, column) => {
    if (/^\.\d/.test(token) || token === "1.2") {
      position += 40 * Number(token);
      return [];
    }
    const [label, width = 1, height = 1] = token.split(":");
    const key = { id: `${row}-${column}`, label, row, x: position, y: row * 40 + (row ? 8 : 0), width: Number(width) * 40 - 4, height: Number(height) * 40 - 5 };
    position += Number(width) * 40;
    return [key];
  });
});

const groups = {
  wasd: keys.filter(key => ["W", "A", "S", "D"].includes(key.label)),
  arrows: keys.filter(key => ["←", "↑", "↓", "→"].includes(key.label)),
  all: keys,
};
const defaultKeys = Object.fromEntries(keys.map(key => [key.id, {
  travel: groups.wasd.includes(key) ? 1.8 : 2,
  press: 0.2,
  release: ["S", "D"].includes(key.label) ? 0.3 : 0.2,
  rt: groups.wasd.includes(key),
  deadzone: 0.15,
  mapping: "Padrão da tecla",
  fnMapping: "Padrão da tecla",
  paint: groups.wasd.includes(key) ? "#55b8a4" : groups.arrows.includes(key) ? "#8b93fa" : "",
}]));
const profiles = [
  { name: "Perfil FPS", copy: "Cópia por aplicar" },
  { name: "Trabalho", copy: "Cópia no PC" },
  { name: "Partida casual", copy: "Cópia no PC" },
  { name: "Slot 4", copy: "Sem cópia no PC" },
];
const sources = {
  favorites: [
    { name: "Competitivo leve", origin: "Favorito de Studio Demo", coverage: ["mapping", "he"],
      details: { mapping: "1 atribuição seria atualizada", he: "2 teclas seriam atualizadas" },
      differences: [["F12 · mapeamento", "Padrão da tecla", "Reproduzir / pausar"], ["W · atuação", "2,00 mm", "1,80 mm"], ["D · Rapid Trigger", "Desligado", "Ativo"]] },
    { name: "Movimento preciso", origin: "Favorito de Laboratório Demo", coverage: ["he", "rgb"],
      details: { he: "2 teclas seriam atualizadas" },
      differences: [["A · atuação", "2,00 mm", "1,75 mm"], ["D · atuação", "2,00 mm", "1,75 mm"], ["RGB · efeito", "Cor fixa", "Onda"]] },
  ],
  publications: [{ name: "FPS equilibrado", origin: "Minha publicação de exemplo", coverage: ["mapping", "he", "rgb"],
    details: { mapping: "1 atribuição seria atualizada", he: "1 tecla seria atualizada" },
    differences: [["F9 · mapeamento", "Padrão da tecla", "Esc"], ["W · atuação", "2,00 mm", "1,65 mm"], ["RGB · efeito", "Cor fixa", "Pintura por tecla"]] }],
  file: [{ name: "Perfil X98 HE (exemplo).json", origin: "Arquivo fictício incluído no mockup", coverage: ["mapping", "he"],
    details: { mapping: "1 atribuição seria atualizada", he: "1 tecla seria atualizada" },
    differences: [["Ins · mapeamento", "Padrão da tecla", "F12"], ["S · soltar RT", "0,20 mm", "0,35 mm"]] }],
};
const scopeNames = {
  mapping: ["Mapeamento", "6 atribuições seriam atualizadas", "As atribuições no destino seriam preservadas"],
  he: ["Atuação e Rapid Trigger", "4 teclas seriam atualizadas", "Os valores magnéticos no destino seriam preservados"],
  rgb: ["Iluminação RGB", "O efeito e os parâmetros seriam atualizados", "Ausente na origem. O RGB atual seria preservado"],
  macros: ["Macros", "Referências seriam atualizadas", "Ausentes na origem. As macros atuais seriam preservadas"],
};
const savedCopies = [
  { name: "Perfil FPS · cópia", origin: "Cópia local do slot 1", coverage: ["mapping", "he", "rgb"] },
  { name: "Trabalho · cópia", origin: "Cópia local do slot 2", coverage: ["mapping", "he"] },
];
const historicVersion = { name: "Trabalho · versão anterior", origin: "Histórico do slot 2", coverage: ["mapping", "he", "rgb"] };
const revisions = [
  { name: "Atuação ajustada em 4 teclas", date: "2026-12-16T17:42:00-03:00", slot: 1, kind: "Cópia no PC", version: savedCopies[0] },
  { name: "Versão antes de importar", date: "2026-12-16T17:18:00-03:00", slot: 2, kind: "Ponto de recuperação", version: historicVersion },
  { name: "Perfil conferido", date: "2026-12-15T16:05:00-03:00", slot: 2, kind: "Gravação confirmada", version: savedCopies[1] },
];

const params = new URLSearchParams(location.search);
const activeNames = profiles.map(profile => profile.name);
const dateFormat = new Intl.DateTimeFormat("pt-BR", { dateStyle: "short", timeStyle: "short", timeZone: "America/Sao_Paulo" });
const decimal = new Intl.NumberFormat("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const state = {
  theme: params.get("tema") === "escuro" ? "dark" : "light",
  active: 1,
  editing: 0,
  selectedKeyIds: new Set(groups.wasd.map(key => key.id)),
  focusKey: groups.wasd[0].id,
  multi: false,
  advanced: false,
  draft: new Map([[groups.wasd[1].id, { release: 0.25 }]]),
  online: true,
  receipt: null,
  libraryTab: "slots",
  slot: 1,
  source: "favorites",
  sourceIndex: 0,
  review: null,
  destination: "slot",
  test: false,
  testStats: { last: "", presses: 0, releases: 0 },
  palette: "#55b8a4",
  layer: "Base",
};
const view = document.querySelector("#view");
const session = document.querySelector("#session");
const dialog = document.querySelector("#dialog");
const announce = document.querySelector("#announcement");
const scenario = document.querySelector("#scenario");
let dialogReturnFocus;

function say(message) {
  announce.textContent = message;
}

function button(label, action, options = {}) {
  const { kind = "", value = "", symbol, disabled, pressed, focus = action + value } = options;
  return `<button class="button ${kind}" type="button" data-action="${action}" data-value="${value}" data-focus="${focus}" ${disabled ? "disabled" : ""} ${pressed === undefined ? "" : `aria-pressed="${pressed}"`}>${symbol ? icon(symbol) : ""}${label}</button>`;
}

function chip(label, action, value, pressed = false) {
  return `<button class="chip" type="button" data-action="${action}" data-focus="${action + value}" data-value="${value}" aria-pressed="${pressed}">${label}</button>`;
}

const editorRoutes = ["teclado", "mapeamento", "iluminacao"];
const currentRoute = () => ["biblioteca", "comunidade", "manutencao", ...editorRoutes].find(route => location.hash === "#" + route) ?? "teclado";
const currentKeys = () => keys.filter(key => state.selectedKeyIds.has(key.id));
const currentValue = (key, property) => state.draft.get(key.id)?.[property] ?? defaultKeys[key.id][property];
const selectedValue = property => {
  const values = new Set(currentKeys().map(key => currentValue(key, property)));
  return values.size === 1 ? values.values().next().value : null;
};
const blocked = () => !state.online || state.receipt?.status === "failed";
const checked = (a, b) => a === b ? "selected" : "";

function heading(title, subtitle, controls = "") {
  return `<header class="page-head"><div><h1>${title}</h1><p>${subtitle}</p></div>${controls ? `<div class="head-actions">${controls}</div>` : ""}</header>`;
}

function editorNav(route) {
  return `<nav class="tabs" aria-label="Editores do teclado">${[
    ["teclado", "Acionamento", "pulse"], ["mapeamento", "Mapeamento", "map"], ["iluminacao", "Iluminação", "light"],
  ].map(([id, name, symbol]) => `<a href="#${id}" ${id === route ? 'aria-current="page"' : ""}>${icon(symbol)}${name}</a>`).join("")}</nav>`;
}

function renderHeader() {
  session.innerHTML = `<div class="context">
    <div class="context-block"><label class="context-label" for="editing">Editando</label><select id="editing" data-focus="editing" name="editing">${profiles.map((profile, index) => `<option value="${index}" ${checked(index, state.editing)}>${profile.name}</option>`).join("")}</select></div>
    <div class="context-block"><span class="context-label">Slot ativo</span><div class="context-value">${state.online ? `<span class="slot-number">${state.active + 1}</span><strong>${activeNames[state.active]}</strong>` : "Indisponível"}</div></div>
  </div>
  <span class="connection ${state.online ? "" : "offline"}">${icon("cable")}${state.online ? "USB conectado · simulado" : "Desconectado"}</span>`;
  document.querySelector("#device-status").textContent = state.online ? "USB simulado · V502" : "Sem conexão simulada";
}

function notice() {
  if (!state.online) {
    return `<div class="notice"><div class="row-start">${icon("cable")}<div><strong>Teclado desconectado</strong><p>Edite a cópia local. Aplicar no teclado fica indisponível.</p></div></div>${button("Simular conexão", "connect", { kind: "small", symbol: "cable" })}</div>`;
  }
  if (state.receipt?.status === "failed") {
    return `<div class="notice error"><div class="row-start">${icon("alert")}<div><strong>Gravação parcial no slot ${state.receipt.slot}</strong><p>A leitura não confirmou todos os ajustes. Confira o slot antes de aplicar outra alteração.</p></div></div>${button("Conferir leitura", "verify", { kind: "small", symbol: "history" })}</div>`;
  }
  if (state.receipt?.status === "success") {
    return `<div class="notice success"><div class="row-start">${icon("check")}<div><strong>Slot ${state.receipt.slot} confirmado</strong><p>A leitura simulada corresponde à revisão de “${state.receipt.name}”.</p></div></div>${button("Ver comprovante", "receipt", { kind: "small", symbol: "file" })}</div>`;
  }
  return "";
}

function board(route) {
  const label = route === "mapeamento" ? "Mapa de atribuições" : route === "iluminacao" ? "Prévia de iluminação" : "Mapa de teclas";
  const on = group => group.length === state.selectedKeyIds.size && group.every(key => state.selectedKeyIds.has(key.id));
  return `<section class="panel" aria-labelledby="board-heading">
    <div class="panel-head"><h2 id="board-heading">${label}</h2></div>
    <div class="group-bar" role="group" aria-label="Selecionar grupo">
      ${chip("WASD", "group", "wasd", on(groups.wasd))}${chip("Setas", "group", "arrows", on(groups.arrows))}
      ${chip("Todas", "group", "all", on(groups.all))}${chip("Limpar seleção", "group", "none", false)}
      ${chip("Seleção múltipla", "multi", "toggle", state.multi)}
    </div>
    <div class="board-window">
      <div class="keyboard-deck">
        <div class="keyboard-keys" role="group" aria-label="Teclas do X98 HE" aria-describedby="key-help">
          ${keys.map(key => {
            const selected = state.selectedKeyIds.has(key.id);
            const paint = route === "iluminacao" ? currentValue(key, "paint") : "";
            const detail = route === "teclado" ? decimal.format(currentValue(key, "travel")) : "";
            const name = route === "teclado" ? `${key.label}, ${detail} milímetros` : key.label;
            return `<button class="key ${key.label.length > 2 ? "mod" : ""} ${state.draft.has(key.id) ? "changed" : ""} ${paint ? "painted" : ""}" type="button" tabindex="${key.id === state.focusKey ? "0" : "-1"}" data-action="key" data-value="${key.id}" data-focus="key${key.id}" aria-label="${name}" aria-pressed="${selected}" style="--x:${key.x / 8.44}%;--y:${key.y / 2.48}%;--w:${key.width / 8.44}%;--h:${key.height / 2.48}%;--paint:${paint || "transparent"}">${key.label}${detail ? `<small class="key-detail" aria-hidden="true">${detail}</small>` : ""}</button>`;
          }).join("")}
        </div>
        <div class="decal" aria-hidden="true"><span>X98 HE</span><i><span></span><span></span><span></span></i></div>
      </div>
    </div>
    <p class="board-legend"><span><i class="legend-dot" aria-hidden="true"></i> Selecionada</span><span><i class="legend-dot change" aria-hidden="true"></i> Alterada</span><span class="hint" id="key-help">Setas para navegar no mapa · Espaço para selecionar</span></p>
  </section>`;
}

function testPanel() {
  const result = testResult();
  return `<section class="panel test-panel" aria-labelledby="test-heading">
    <div><h2 id="test-heading">Teste de teclas</h2><p class="muted">Eventos da página e exemplos simulados.</p></div>
    <div class="test-actions">${state.test ? `<span class="test-zone" id="test-zone" tabindex="0" aria-label="Área de teste. Pressione uma tecla com esta área em foco.">${result}</span>${button("Simular W", "test-demo", { kind: "small" })}` : ""}
    ${button(state.test ? "Encerrar" : "Iniciar teste", "test", { kind: "small", symbol: state.test ? "close" : "play" })}</div>
  </section>`;
}

function measure(label, property, limits) {
  const value = selectedValue(property);
  return `<div class="measure"><label for="${property}">${label}</label><span class="number-box"><input type="number" id="${property}" name="${property}" data-measure="${property}" data-focus="${property}" min="${limits[0]}" max="${limits[1]}" step="0.05" inputmode="decimal" autocomplete="off" ${value === null ? 'placeholder="Misto…"' : `value="${value.toFixed(2)}"`}><span>mm</span></span></div>`;
}

function selectField(id, label, items, value) {
  return `<div class="field-select"><label for="${id}">${label}</label><select id="${id}" name="${id}" data-focus="${id}">${items.map(item => `<option value="${item}" ${checked(item, value)}>${item}</option>`).join("")}</select></div>`;
}

function heFields() {
  const travel = selectedValue("travel");
  const rt = selectedValue("rt");
  const mixed = ["travel", "press", "release", "rt"].some(property => selectedValue(property) === null);
  return `<div class="field-group"><h3>Pontos de atuação</h3>${measure("Acionamento", "travel", [0.1, 4])}
    ${travel !== null ? `<div class="ruler" role="img" aria-label="Acionamento em ${decimal.format(travel)} na escala de exemplo de zero a quatro milímetros" style="--position:${travel * 25}%"><div class="ruler-track"></div><div class="ruler-marks"><span>0</span><span>1</span><span>2</span><span>3</span><span>4 mm</span></div></div>` : ""}
    </div>
    <div class="field-group"><label class="switch-line" for="rt"><strong>Rapid Trigger</strong><input id="rt" name="rt" data-focus="rt" type="checkbox" ${rt ? "checked" : ""}></label>
    ${measure("Pressão", "press", [0.05, 2])}${measure("Soltura", "release", [0.05, 2])}
    ${mixed ? `<p class="mixed-help">${icon("info")}A seleção tem valores diferentes. Só os campos editados serão uniformizados.</p>` : ""}
    </div>
    <details class="advanced" ${state.advanced ? "open" : ""}><summary>Ajustes avançados</summary>${measure("Zona morta", "deadzone", [0, 2])}</details>`;
}

const mappingProperty = () => state.layer === "Fn" ? "fnMapping" : "mapping";

function mappingFields() {
  const selected = selectedValue(mappingProperty());
  return `<div class="field-group"><h3>Camada</h3>${selectField("layer", "Camada da tecla", ["Base", "Fn"], state.layer)}
    <p>A seleção continua ao mudar de camada.</p></div>
    <div class="field-group"><h3>Atribuição</h3>
    ${selectField("mapping", "Função da seleção", ["Padrão da tecla", "Esc", "F12", "Reproduzir / pausar", ...(selected === null ? ["Vários valores"] : [])], selected ?? "Vários valores")}
    <p>A atribuição da camada escolhida entra na revisão antes de aplicar.</p></div>`;
}

function rgbFields() {
  const shades = [["#55b8a4", "Verde água"], ["#8b93fa", "Índigo"], ["#f5bf76", "Âmbar"], ["#ed8097", "Rosa"], ["#f5f4ed", "Branco"]];
  return `<div class="field-group"><h3>Pintura por tecla</h3>
    <div class="swatches" role="group" aria-label="Cores de exemplo">${shades.map(([color, name]) => `<button type="button" class="swatch" data-action="paint-palette" data-value="${color}" data-focus="paint${color}" aria-label="${name}" aria-pressed="${state.palette === color}" style="--paint:${color}"><span></span></button>`).join("")}</div>
    ${button("Pintar seleção", "paint-apply", { kind: "small", symbol: "light" })}
    ${button("Limpar cor", "paint-clear", { kind: "small quiet" })}
    </div><div class="field-group"><h3>Destino da pintura</h3><p>A prévia fica no rascunho. Na revisão, confirme se quer guardá-la no PC ou aplicar no slot ativo.</p></div>`;
}

function inspector(route) {
  const selected = currentKeys();
  return `<aside class="panel inspector" aria-labelledby="inspector-heading">
    <div class="heading-line"><h2 id="inspector-heading">Seleção</h2><small class="muted">${selected.length} ${selected.length === 1 ? "tecla" : "teclas"}</small></div>
    ${selected.length ? `<div class="inspector-keys">${selected.slice(0, 7).map(key => `<span class="slot-number">${key.label}</span>`).join("")}${selected.length > 7 ? `<small class="muted">+${selected.length - 7}</small>` : ""}</div>
    ${route === "teclado" ? heFields() : route === "mapeamento" ? mappingFields() : rgbFields()}`
    : '<p class="muted">Selecione uma tecla, WASD ou Setas para editar.</p>'}
  </aside>`;
}

function operations() {
  const count = state.draft.size;
  return `<div class="operation">
    <div class="operation-copy">${icon(count ? "pulse" : "check")}<span><strong>${count === 1 ? "1 tecla com ajustes pendentes" : count ? `${count} teclas com ajustes pendentes` : "Nenhum ajuste pendente"}</strong><small>${count ? "Prévia de edição do perfil" : "Você pode continuar ajustando a seleção"}</small></span></div>
    <div class="actions">${count ? button("Descartar", "discard", { kind: "quiet" }) : ""}${button("Guardar no PC", "save", { symbol: "save" })}${button("Revisar e aplicar", "apply", { kind: "primary", symbol: "arrow", disabled: !count || blocked() })}</div>
  </div>`;
}

function editor(route) {
  const texts = {
    teclado: ["Acionamento", "Ajuste a profundidade das teclas e a resposta do Rapid Trigger."],
    mapeamento: ["Mapeamento", "Escolha uma tecla e edite a atribuição na camada desejada."],
    iluminacao: ["Iluminação", "Pinte teclas no mapa e confira a prévia antes de aplicar."],
  };
  return `${heading(...texts[route])}${editorNav(route)}${notice()}
    <div class="workbench"><div class="editor-column">${board(route)}${testPanel()}</div>${inspector(route)}</div>${operations()}`;
}

function mark(label, kind = "", symbol = "") {
  return `<span class="status-mark ${kind}">${symbol ? icon(symbol) : ""}${label}</span>`;
}

function library() {
  const index = state.slot;
  const selectedSlot = state.online && index === state.active;
  const head = heading("Biblioteca", "Slots do teclado, cópias no PC e histórico de perfis.", button("Importar perfil", "import", { kind: "primary", symbol: "download" }));
  const tabs = `<div class="tabs" role="group" aria-label="Seções da biblioteca">${[
    ["slots", "Slots do teclado", "keyboard"], ["copies", "Cópias no PC", "library"], ["history", "Histórico", "history"],
  ].map(([value, label, symbol]) => button(label, "library-tab", { value, pressed: state.libraryTab === value, symbol })).join("")}</div>`;
  const slotList = `<section class="panel">
    <div class="panel-head"><h2>No teclado</h2><small class="muted">4 posições</small></div>
    <ul class="slot-list">${profiles.map((item, number) => `<li class="slot-row ${index === number ? "is-selected" : ""}">
      <button class="slot-pick" type="button" data-action="slot" data-value="${number}" data-focus="slot${number}" aria-pressed="${number === index}">
        <span class="slot-number">${number + 1}</span><span><span class="slot-title">${activeNames[number]}</span><small>${item.copy}</small></span>
      </button>
      <div class="actions">${state.online && number === state.active ? mark("Em uso", "", "check") : ""}${number === state.editing ? mark("Em edição", "selected-tag") : ""}</div>
    </li>`).join("")}</ul></section>`;
  const side = `<div><section class="panel side-panel"><div class="heading-line"><h2>${activeNames[index]}</h2></div>
    <p>${selectedSlot ? `Slot ${index + 1} · ativo no teclado` : `Slot ${index + 1} · ${state.online ? "selecionado na Biblioteca" : "última cópia no PC"}`}</p>
    <div class="actions">${button("Abrir para editar", "open-slot", { kind: "primary", symbol: "map" })}
    ${button("Guardar no PC", "save-slot", { symbol: "save" })}
    ${!selectedSlot && state.online ? button("Ativar slot", "activate", { disabled: blocked() }) : ""}</div>
  </section>
  <section class="panel side-panel"><h3>Aplicação e recuperação</h3><p>Revise a cópia antes de substituir o conteúdo do slot ativo.</p>
    <div class="actions">${button("Aplicar no teclado", "apply-slot", { disabled: !selectedSlot || blocked() })}${button("Restaurar padrões", "reset-slot", { disabled: !selectedSlot || blocked(), symbol: "history" })}${button("Ver histórico", "library-tab", { kind: "quiet", value: "history" })}</div>
  </section></div>`;
  const details = {
    slots: slotList,
    copies: `<section class="panel"><div class="panel-head"><h2>Cópias locais</h2><small class="muted">${savedCopies.length} perfis</small></div><ul class="record-list">
      ${savedCopies.map((copy, number) => record(copy, "review-copy", number, "Revisar cópia")).join("")}</ul></section>`,
    history: `<section class="panel"><div class="panel-head"><h2>Histórico</h2><small class="muted">Todos os slots</small></div><ul class="record-list">
      ${revisions.map((revision, number) => `<li class="record"><div><strong>${revision.name}</strong><p class="item-meta">${icon("history")} Slot ${revision.slot} · ${revision.kind} · ${dateFormat.format(new Date(revision.date))}</p></div>${button("Restaurar versão", "history-review", { value: number, kind: "small" })}</li>`).join("")}</ul></section>`,
  };
  return `${head}${tabs}${notice()}<div class="library-layout">${details[state.libraryTab]}${side}</div>`;
}

function record(entry, action, value, label) {
  return `<li class="record"><div><strong>${entry.name}</strong><p class="item-meta">${icon("file")} X98 HE · ${entry.origin}</p></div>${button(label, action, { value, kind: "small", symbol: "arrow" })}</li>`;
}

function community() {
  return `${heading("Comunidade", "Explore perfis de exemplo compatíveis com o X98 HE.", button("Importar perfil", "import", { kind: "primary", symbol: "download" }))}
  ${notice()}<div class="library-layout"><section class="panel"><div class="panel-head"><h2>Favoritos</h2>${mark("X98 HE", "selected-tag")}</div>
  <ul class="record-list">${sources.favorites.map((item, index) => record(item, "community-favorite", index, "Usar este perfil")).join("")}</ul></section>
  <section class="panel"><div class="panel-head"><h2>Minhas publicações</h2></div><ul class="record-list">${sources.publications.map((item, index) => record(item, "community-publication", index, "Usar este perfil")).join("")}</ul></section></div>`;
}

function maintenance() {
  return `${heading("Manutenção", "Confira o estado do dispositivo e a última aplicação simulada.")}${notice()}
    <div class="library-layout"><section class="panel side-panel"><h2>Dispositivo</h2>
    <div class="info-row"><strong>Modelo</strong><span>Attack Shark X98 HE</span></div>
    <div class="info-row"><strong>Conexão</strong><span>${state.online ? "USB simulado" : "Desconectado"}</span></div>
    <div class="info-row"><strong>Firmware de exemplo</strong><span>${state.online ? "V502" : "Indisponível"}</span></div>
    <div class="info-row"><strong>Taxa configurada</strong><span>Não confirmada</span></div></section>
    <section class="panel side-panel"><h2>Recuperação</h2><p>Os cenários usam comprovantes e perfis fictícios.</p><div class="actions">${button("Ver histórico", "show-history", { symbol: "history" })}${button("Referências de design", "references", { symbol: "info" })}</div></section></div>`;
}

const views = { biblioteca: library, comunidade: community, manutencao: maintenance };

function render(preserveFocus = true) {
  const focus = preserveFocus ? document.activeElement?.dataset.focus : "";
  const route = currentRoute();
  document.documentElement.dataset.theme = state.theme;
  document.querySelector('meta[name="theme-color"]').content = state.theme === "dark" ? "#14171e" : "#f3f2ec";
  document.querySelectorAll('[data-action="theme"]').forEach(element => {
    element.setAttribute("aria-pressed", String(element.dataset.value === state.theme));
  });
  document.querySelectorAll("[data-nav]").forEach(link => {
    const active = link.dataset.nav === (editorRoutes.includes(route) ? "teclado" : route);
    if (active) link.setAttribute("aria-current", "page");
    else link.removeAttribute("aria-current");
  });
  renderHeader();
  view.innerHTML = views[route] ? views[route]() : editor(route);
  const rt = document.querySelector("#rt");
  if (rt) rt.indeterminate = selectedValue("rt") === null;
  if (focus && !dialog.open) document.querySelector(`[data-focus="${CSS.escape(focus)}"]`)?.focus({ preventScroll: true });
}

function frameDialog(title, subtitle, content, footer) {
  const prior = dialog.open ? document.activeElement?.dataset.focus : "";
  if (!dialog.open) dialogReturnFocus = document.activeElement;
  dialog.innerHTML = `<header class="dialog-head"><div><h2 id="dialog-title" tabindex="-1">${title}</h2><p>${subtitle}</p></div><button class="button quiet small" type="button" data-action="close" aria-label="Fechar diálogo">${icon("close")}</button></header>
    <div class="dialog-body">${content}</div><footer class="dialog-foot">${footer}</footer>`;
  if (!dialog.open) dialog.showModal();
  (prior && dialog.querySelector(`[data-focus="${CSS.escape(prior)}"]`) || dialog.querySelector("#dialog-title")).focus({ preventScroll: true });
}

function scope(record) {
  return `<ul class="scope-list">${Object.entries(scopeNames).map(([key, [label, change, preserve]]) => {
    const included = record.coverage.includes(key);
    return `<li class="scope">${icon(included ? "check" : "info")}<span><strong>${label}</strong><small>${included ? (record.details?.[key] ?? change) : preserve}</small></span></li>`;
  }).join("")}</ul>`;
}

function sourceControls() {
  return `<section class="source-picker"><h3>Origem do perfil</h3>
    <div class="group-bar">${chip("Favoritos", "source", "favorites", state.source === "favorites")}${chip("Publicações", "source", "publications", state.source === "publications")}${chip("Arquivo", "source", "file", state.source === "file")}</div>
    <ul class="source-list">${sources[state.source].map((item, index) => `<li><button class="source-card" type="button" data-action="source-record" data-value="${index}" data-focus="source-record${index}" aria-pressed="${state.sourceIndex === index}"><strong>${item.name}</strong><small>${item.origin}</small></button></li>`).join("")}</ul></section>`;
}

function reviewRecord() {
  return state.review.kind === "import" ? sources[state.source][state.sourceIndex] : state.review.record;
}

function differences(record) {
  const demoRows = record.differences ?? [
    ...(record.coverage.includes("mapping") ? [["F12", "Padrão da tecla", "Reproduzir / pausar"]] : []),
    ...(record.coverage.includes("he") ? [["W · atuação", "2,00 mm", "1,80 mm"], ["D · Rapid Trigger", "Desligado", "Ativo"]] : []),
    ...(record.coverage.includes("rgb") ? [["RGB · efeito", "Cor fixa", "Paleta do perfil"]] : []),
  ];
  return `<details><summary>Ver diferenças de exemplo</summary><table class="diff-table"><thead><tr><th scope="col">Ajuste</th><th scope="col">Antes</th><th scope="col">Depois</th></tr></thead><tbody>
  ${demoRows.map(row => `<tr>${row.map(value => `<td>${value}</td>`).join("")}</tr>`).join("")}
  </tbody></table></details>`;
}

function review() {
  const kind = state.review.kind;
  const record = reviewRecord();
  const titles = { import: "Revisar importação", apply: "Revisar aplicação", restore: "Restaurar versão", reset: "Restaurar padrões do slot" };
  const local = state.destination === "local";
  const destinationName = state.online ? `Slot ${state.active + 1} · ativo · ${activeNames[state.active]}` : "Slot ativo indisponível";
  const sample = kind === "import" ? sources[state.source][state.sourceIndex] : null;
  const summary = `<div class="selected-summary"><strong>${record.name}</strong><div class="item-meta">${icon("file")} X98 HE · ${record.origin}</div></div>`;
  frameDialog(titles[kind], "Confira a origem, o destino e o que seria substituído.", `<div class="review-layout">
    ${sample ? sourceControls() : `<div class="source-picker"><h3>Versão escolhida</h3>${summary}${kind === "reset" ? '<p class="muted">Neste exemplo, o RGB seria preservado por falta de referência confirmada de fábrica.</p>' : ""}</div>`}
    <section class="review-content"><h3>Destino e cobertura</h3>${sample ? summary : ""}
    <div class="field-select"><label for="destination">Onde guardar</label><select id="destination" name="destination" data-focus="destination">
      <option value="slot" ${local ? "" : "selected"} ${blocked() ? "disabled" : ""}>${destinationName}</option>
      <option value="local" ${local ? "selected" : ""}>Guardar no PC</option>
    </select></div>${scope(record)}${differences(record)}</section>
    </div>`, `<small>${local ? "A versão ficaria na Biblioteca." : "A aplicação passaria por leitura de confirmação."}</small>
    <div class="actions">${button("Cancelar", "close", { kind: "quiet" })}${!local ? button("Simular falha", "outcome", { value: "failed", disabled: blocked() }) : ""}${button(local ? "Guardar no PC" : "Confirmar gravação simulada", "outcome", { value: "success", kind: "primary", disabled: !local && blocked() })}</div>`);
}

function openReview(kind, record) {
  state.review = { kind, record };
  state.destination = blocked() ? "local" : "slot";
  review();
}

function draftRecord() {
  const properties = new Set([...state.draft.values()].flatMap(value => Object.keys(value)));
  const he = ["travel", "press", "release", "rt", "deadzone"].some(property => properties.has(property));
  const mapping = properties.has("mapping") || properties.has("fnMapping");
  const count = state.draft.size;
  const labels = {
    travel: "Atuação", press: "Pressão RT", release: "Soltura RT", rt: "Rapid Trigger", deadzone: "Zona morta",
    mapping: "Mapeamento base", fnMapping: "Mapeamento Fn", paint: "Cor",
  };
  const format = value => {
    if (typeof value === "number") return decimal.format(value) + " mm";
    if (typeof value === "boolean") return value ? "Ativo" : "Desligado";
    return value || "Sem cor";
  };
  return {
    name: profiles[state.editing].name, origin: "Rascunho de edição",
    coverage: [...(mapping ? ["mapping"] : []), ...(he ? ["he"] : []), ...(properties.has("paint") ? ["rgb"] : [])],
    details: { he: `Ajustes em ${count} ${count === 1 ? "tecla" : "teclas"} do rascunho`, mapping: "Atribuições editadas neste rascunho", rgb: "Pintura editada neste rascunho" },
    differences: keys.filter(key => state.draft.has(key.id)).flatMap(key => Object.entries(state.draft.get(key.id)).map(([field, value]) =>
      [key.label + " · " + labels[field], format(defaultKeys[key.id][field]), format(value)])),
  };
}

function updateSelection(property, value) {
  currentKeys().forEach(key => {
    const changes = { ...state.draft.get(key.id) };
    if (value === defaultKeys[key.id][property]) delete changes[property];
    else changes[property] = value;
    if (Object.keys(changes).length) state.draft.set(key.id, changes);
    else state.draft.delete(key.id);
  });
  say("Prévia atualizada. As mudanças estão no rascunho.");
  render();
}

function saveLocal(record) {
  const name = record.name.endsWith("· cópia") ? record.name : record.name + " · cópia";
  if (!savedCopies.some(item => item.name === name)) {
    savedCopies.unshift({ ...record, name, origin: "Guardado nesta demonstração" });
  }
  say("Cópia guardada na Biblioteca desta demonstração.");
  frameDialog("Cópia guardada no PC", "Demonstração com dados em memória.", `<p>“${name}” ficou disponível em <strong>Biblioteca → Cópias no PC</strong>.</p>`,
    `<small>${state.draft.size ? "A prévia de edição permanece aberta." : "A cópia está pronta para revisão."}</small><div class="actions">${button("Concluir", "close", { kind: "quiet" })}${button("Ver cópias no PC", "show-copies", { kind: "primary" })}</div>`);
}

function writeOutcome(result) {
  const record = reviewRecord();
  if (state.destination === "local") return saveLocal(record);
  if (blocked()) return;
  state.receipt = { status: result, name: record.name, slot: state.active + 1, kind: state.review.kind, coverage: record.coverage };
  if (result === "success") {
    activeNames[state.active] = record.name;
    if (state.review.kind === "apply") state.draft.clear();
  }
  dialog.close();
  scenario.value = result;
  render(false);
  say(result === "success" ? "Gravação simulada confirmada." : "Resultado parcial. Nova aplicação bloqueada.");
  view.querySelector(".notice button")?.focus({ preventScroll: true });
}

function verify() {
  const receipt = state.receipt;
  frameDialog("Conferir leitura", `Slot ${receipt.slot} · “${receipt.name}”`,
    `<p>Escolha o resultado da leitura simulada. Só a leitura correspondente à revisão libera outra aplicação.</p>`,
    `<small>Operação simulada</small><div class="actions">${button("Leitura divergente", "verify-result", { value: "failed" })}${button("Leitura correspondente", "verify-result", { value: "success", kind: "primary" })}</div>`);
}

function receiptDialog() {
  const item = state.receipt;
  frameDialog("Comprovante de gravação", `Slot ${item.slot} · “${item.name}”`, `<div class="stack">
    ${mark("Confirmado por leitura simulada", "", "check")}<p>O retorno corresponde à versão revisada nesta demonstração.</p></div>`, `<small>Comprovante fictício</small>${button("Fechar", "close", { kind: "primary" })}`);
}

function references() {
  frameDialog("Referências de design", "Os padrões de organização são os mesmos nos dois temas.", `<ul class="reference-list">
    <li><strong>Contexto de edição e slot ativo</strong><small>G HUB e Wootility</small></li>
    <li><strong>Mapa, inspeção por tecla, valores mistos e teste</strong><small>Wootility e Keychron Launcher HE</small></li>
    <li><strong>Biblioteca, memória e recuperação</strong><small>Wootility e iCUE</small></li>
    <li><strong>Revisão por destino e por categoria</strong><small>iCUE e HyperX NGENUITY</small></li>
    <li><strong>Mapeamento por camada e RGB no teclado</strong><small>VIA, Keychron Launcher, Corsair iCUE e NZXT CAM</small></li>
    <li><strong>Claro e escuro</strong><small>Mineral com azul-petróleo na versão clara. Grafite azulado e índigo na versão escura, com densidade e foco na área de trabalho inspirados em G HUB, iCUE e Wootility.</small></li>
    </ul>`, `<small>Mockup isolado</small>${button("Fechar", "close", { kind: "primary" })}`);
}

function editProfile(index) {
  if (state.editing === index) return;
  if (state.draft.size) {
    frameDialog("Trocar perfil em edição", "A seleção de edição é independente do slot ativo.", "<p>O rascunho atual tem ajustes pendentes. Você pode voltar e guardá-lo na Biblioteca antes de trocar de perfil.</p>",
      `<small>O slot ativo fica como está.</small><div class="actions">${button("Voltar ao rascunho", "close", { kind: "quiet" })}${button("Descartar e trocar", "change-profile", { kind: "primary", value: index })}</div>`);
    render(false);
  } else {
    state.editing = index;
    render();
  }
}

function setScenario(value) {
  state.online = value !== "offline";
  state.receipt = ["success", "failed"].includes(value) ? { status: value, name: "Perfil FPS", slot: state.active + 1, kind: "apply", coverage: ["he"] } : null;
  if (value === "pending") {
    groups.wasd.forEach(key => state.draft.set(key.id, { travel: 1.55 }));
  } else if (value === "success") {
    state.draft.clear();
    activeNames[state.active] = "Perfil FPS";
  } else if (value === "default") {
    state.draft = new Map([[groups.wasd[1].id, { release: 0.25 }]]);
    activeNames[state.active] = profiles[state.active].name;
  }
  render();
  say(scenario.selectedOptions[0].textContent + ". Cenário de demonstração.");
}

function changeGroup(value) {
  const selection = groups[value] ?? [];
  state.selectedKeyIds = new Set(selection.map(key => key.id));
  if (selection.length) state.focusKey = selection[0].id;
  render();
  say(`${state.selectedKeyIds.size} teclas selecionadas.`);
}

function toggleKey(id, additive) {
  state.focusKey = id;
  if (!additive) state.selectedKeyIds = new Set([id]);
  else if (state.selectedKeyIds.has(id)) state.selectedKeyIds.delete(id);
  else state.selectedKeyIds.add(id);
  render();
}

function moveKeyboardFocus(event) {
  const id = event.target.dataset.value;
  const key = keys.find(item => item.id === id);
  const direction = { ArrowUp: -1, ArrowDown: 1, ArrowLeft: -1, ArrowRight: 1 }[event.key];
  if (!key || !direction) return;
  event.preventDefault();
  const row = keys.filter(item => item.row === key.row);
  const next = event.key === "ArrowLeft" || event.key === "ArrowRight"
    ? row[row.indexOf(key) + direction]
    : keys.filter(item => item.row === key.row + direction).sort((a, b) => Math.abs(a.x - key.x) - Math.abs(b.x - key.x))[0];
  if (!next) return;
  const target = view.querySelector(`[data-focus="key${next.id}"]`);
  event.target.tabIndex = -1;
  target.tabIndex = 0;
  state.focusKey = next.id;
  target.focus();
}

function testEvent(key, type) {
  state.testStats.last = key === " " ? "Espaço" : key.length === 1 ? key.toUpperCase() : key;
  state.testStats[type === "keydown" ? "presses" : "releases"]++;
  document.querySelector("#test-zone").textContent = testResult();
}

function testResult() {
  const { last, presses, releases } = state.testStats;
  return last ? `${last} · ${presses} ${presses === 1 ? "pressão" : "pressões"} / ${releases} ${releases === 1 ? "soltura" : "solturas"}` : "Pressione uma tecla";
}

const actions = {
  theme(value) { state.theme = value; render(); },
  group: changeGroup,
  multi() { state.multi = !state.multi; render(); },
  key(value, event) { toggleKey(value, state.multi || event.shiftKey || event.ctrlKey || event.metaKey); },
  test() { state.test = !state.test; render(); if (state.test) document.querySelector("#test-zone").focus(); },
  "test-demo"() { testEvent("W", "keydown"); testEvent("W", "keyup"); say("Uma pressão e uma soltura de W simuladas."); },
  "paint-palette"(value) { state.palette = value; render(); },
  "paint-apply"() { updateSelection("paint", state.palette); },
  "paint-clear"() { updateSelection("paint", ""); },
  "library-tab"(value) { state.libraryTab = value; render(); },
  "show-copies"() { if (dialog.open) dialog.close(); state.libraryTab = "copies"; location.hash = "biblioteca"; render(); },
  "show-history"() { state.libraryTab = "history"; location.hash = "biblioteca"; render(); },
  slot(value) { state.slot = Number(value); render(); },
  "open-slot"() { editProfile(state.slot); if (!dialog.open) location.hash = "teclado"; },
  "change-profile"(value) { state.draft.clear(); state.editing = Number(value); dialog.close(); location.hash = "teclado"; render(); },
  activate() {
    if (blocked() || state.slot === state.active) return;
    frameDialog("Ativar slot", `Slot ${state.slot + 1} · “${activeNames[state.slot]}”`, "<p>A ativação simulada troca o slot em uso. O perfil em edição permanece o mesmo.</p>",
      `<small>Operação simulada</small><div class="actions">${button("Cancelar", "close", { kind: "quiet" })}${button("Confirmar ativação", "confirm-activate", { kind: "primary" })}</div>`);
  },
  "confirm-activate"() { state.active = state.slot; dialog.close(); render(); say("Slot ativo atualizado no mockup."); },
  save() { saveLocal(draftRecord()); },
  "save-slot"() { saveLocal({ name: profiles[state.slot].name, coverage: ["mapping", "he"], origin: "Biblioteca" }); },
  apply() { if (!blocked() && state.draft.size) openReview("apply", draftRecord()); },
  "apply-slot"() {
    if (blocked() || state.slot !== state.active) return;
    openReview("apply", { name: profiles[state.slot].name, origin: "Cópia no PC", coverage: ["mapping", "he"] });
  },
  "reset-slot"() {
    if (blocked() || state.slot !== state.active) return;
    openReview("reset", { name: "Padrões do slot " + (state.active + 1), origin: "Padrões fictícios do modelo", coverage: ["mapping", "he"], details: { mapping: "As teclas voltariam ao mapeamento padrão", he: "Acionamento padrão e Rapid Trigger desligado" } });
  },
  "review-copy"(value) { openReview("restore", savedCopies[Number(value)]); },
  "history-review"(value) { openReview("restore", revisions[Number(value)].version); },
  discard() {
    frameDialog("Descartar ajustes pendentes", "O rascunho voltará à referência do mockup.", "<p>Cópias guardadas na Biblioteca continuam disponíveis.</p>",
      `<small>Alteração local</small><div class="actions">${button("Cancelar", "close", { kind: "quiet" })}${button("Descartar rascunho", "confirm-discard", { kind: "primary" })}</div>`);
  },
  "confirm-discard"() { state.draft.clear(); dialog.close(); render(); say("Rascunho descartado."); },
  import() { openReview("import"); },
  "community-favorite"(value) { state.source = "favorites"; state.sourceIndex = Number(value); openReview("import"); },
  "community-publication"(value) { state.source = "publications"; state.sourceIndex = Number(value); openReview("import"); },
  source(value) { state.source = value; state.sourceIndex = 0; review(); },
  "source-record"(value) { state.sourceIndex = Number(value); review(); },
  outcome: writeOutcome,
  close() { dialog.close(); },
  connect() { scenario.value = "default"; state.online = true; render(); say("Conexão USB simulada."); },
  verify,
  "verify-result"(value) {
    state.receipt.status = value;
    if (value === "success") {
      activeNames[state.active] = state.receipt.name;
      if (state.receipt.kind === "apply") state.draft.clear();
    }
    scenario.value = value;
    dialog.close();
    render(false);
    say(value === "success" ? "Leitura correspondente. Aplicação liberada." : "Leitura divergente. O bloqueio continua ativo.");
    view.querySelector(".notice button")?.focus({ preventScroll: true });
  },
  receipt: receiptDialog,
  references,
};

document.addEventListener("click", event => {
  const target = event.target.closest("button[data-action]");
  if (target && !target.disabled) actions[target.dataset.action]?.(target.dataset.value, event);
});
document.addEventListener("change", event => {
  const input = event.target;
  if (input === scenario) setScenario(input.value);
  else if (input.id === "editing") editProfile(Number(input.value));
  else if (input.dataset.measure) {
    if (input.value !== "" && input.validity.valid) updateSelection(input.dataset.measure, input.valueAsNumber);
    else if (input.value !== "") input.reportValidity();
  } else if (input.id === "rt") updateSelection("rt", input.checked);
  else if (input.id === "mapping" && input.value !== "Vários valores") updateSelection(mappingProperty(), input.value);
  else if (input.id === "layer") { state.layer = input.value; render(); say("Camada " + input.value + " selecionada."); }
  else if (input.id === "destination") {
    state.destination = input.value;
    review();
  }
});
document.addEventListener("keydown", event => {
  if (event.target.matches("[data-action='key']")) moveKeyboardFocus(event);
  if (event.target.id === "test-zone" && !event.repeat && event.key !== "Tab") {
    if (event.key === " " || event.key.startsWith("Arrow")) event.preventDefault();
    testEvent(event.key, "keydown");
  }
});
document.addEventListener("keyup", event => {
  if (event.target.id === "test-zone" && event.key !== "Tab") testEvent(event.key, "keyup");
});
view.addEventListener("toggle", event => {
  if (event.target.matches("details.advanced")) state.advanced = event.target.open;
}, true);
dialog.addEventListener("close", () => dialogReturnFocus?.focus({ preventScroll: true }));
window.addEventListener("hashchange", () => {
  render(false);
  view.querySelector("h1")?.setAttribute("tabindex", "-1");
  view.querySelector("h1")?.focus({ preventScroll: true });
  window.scrollTo(0, 0);
});

document.querySelectorAll("[data-icon]").forEach(element => { element.innerHTML = icon(element.dataset.icon); });
render(false);
