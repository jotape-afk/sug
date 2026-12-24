// SUG Mosaico: mosaico com prioridade, igual ao protótipo.
// Meta+T liga e desliga. 1 = principal (espaço grande), 2 = médio, 3 = apoio (coluna no canto), 0 = fica fora.
// Arrastar uma janela em cima de outra troca as duas de lugar e de prioridade.
// Meta+Shift+Cima deixa a janela atual como principal; Meta+Shift+Baixo, como apoio.
// Jogos e janelas em tela cheia nunca entram.

const PADRAO = {
    "org.kde.dolphin": 1, "dolphin": 1, "org.mozilla.firefox": 1, "firefox": 1,
    "google-chrome": 1, "brave-browser": 1, "chromium": 1, "code": 1, "codium": 1,
    "libreoffice": 1, "libreoffice-writer": 1, "libreoffice-calc": 1, "org.kde.kdenlive": 1,
    "steam": 1, "systemsettings": 1, "org.kde.systemsettings": 1, "org.kde.kate": 1,
    "org.kde.konsole": 2, "konsole": 2, "discord": 2, "com.discordapp.discord": 2,
    "vesktop": 2, "org.kde.okular": 2, "okular": 2, "org.kde.gwenview": 2, "gwenview": 2,
    "spotify": 3, "com.spotify.client": 3, "org.kde.elisa": 3, "elisa": 3,
    "org.kde.kwrite": 3, "kwrite": 3, "io.missioncenter.missioncenter": 3, "missioncenter": 3,
    "org.kde.kcalc": 3, "kcalc": 3, "com.obsproject.studio": 3, "obs": 3,
    "org.pulseaudio.pavucontrol": 3, "pavucontrol": 3
};
const GAP = 8;
let ligado = false;
let ordem = [];                 // ids das janelas, na ordem do mosaico
const manual = {};              // id -> prioridade escolhida arrastando ou pelo atalho
const antes = {};               // id -> posição antes de ligar o mosaico
const ligadas = {};             // id -> sinais já conectados

const id = w => String(w.internalId);
const porId = i => workspace.windowList().find(w => id(w) === i);

// prioridades escolhidas em Ajustes do SUG > Janelas (ficam no kwinrc, grupo Script-sug-mosaico)
let escolhidas = {};
function lerEscolhidas() {
    try { escolhidas = JSON.parse(readConfig("prioridades", "{}") || "{}"); } catch (e) { escolhidas = {}; }
}
lerEscolhidas();
if (options.configChanged) options.configChanged.connect(() => { lerEscolhidas(); if (ligado) organizar(); });

function prioridadePadrao(w) {
    const d = (w.desktopFileName || "").toLowerCase(), c = (w.resourceClass || "").toLowerCase();
    for (const k of [d, c, d.split(".").pop()]) if (k && k in escolhidas) return escolhidas[k];
    if (d in PADRAO) return PADRAO[d];
    if (c in PADRAO) return PADRAO[c];
    return 1;
}
const prioridade = w => (id(w) in manual) ? manual[id(w)] : prioridadePadrao(w);

function ehJogo(w) {
    const c = (w.resourceClass || "").toLowerCase();
    return c.startsWith("steam_app_") || c === "gamescope" || c.endsWith(".exe") || w.fullScreen;
}
function naTelaAtual(w) {
    const d = workspace.currentDesktop;
    return w.output === workspace.activeScreen && (w.onAllDesktops || w.desktops.some(x => x.id === d.id));
}
const entra = w => w && w.normalWindow && !w.minimized && w.resizeable && w.moveable &&
    !w.skipTaskbar && !ehJogo(w) && naTelaAtual(w) && prioridade(w) > 0;

function por(w, r) {
    w.frameGeometry = { x: Math.round(r.x), y: Math.round(r.y), width: Math.round(r.width), height: Math.round(r.height) };
}
function dividir(L, r) {
    for (let i = 0; i < L.length; i++) {
        if (i === L.length - 1) { por(L[i], r); break; }
        if (r.width > r.height * 1.05) {
            const a = (r.width - GAP) / 2;
            por(L[i], { x: r.x, y: r.y, width: a, height: r.height });
            r = { x: r.x + a + GAP, y: r.y, width: a, height: r.height };
        } else {
            const a = (r.height - GAP) / 2;
            por(L[i], { x: r.x, y: r.y, width: r.width, height: a });
            r = { x: r.x, y: r.y + a + GAP, width: r.width, height: a };
        }
    }
}
function empilhar(L, r, deitado) {
    const p = L.map(w => prioridade(w) === 2 ? 2 : 1), t = p.reduce((a, b) => a + b, 0);
    const tam = (deitado ? r.width : r.height) - GAP * (L.length - 1);
    let o = deitado ? r.x : r.y;
    L.forEach((w, i) => {
        const s = tam * p[i] / t;
        por(w, deitado ? { x: o, y: r.y, width: s, height: r.height } : { x: r.x, y: o, width: r.width, height: s });
        o += s + GAP;
    });
}
function organizar() {
    if (!ligado) return;
    const todas = workspace.windowList().filter(entra), ids = todas.map(id);
    ordem = ordem.filter(i => ids.includes(i));
    ids.forEach(i => { if (!ordem.includes(i)) ordem.push(i); });
    const L = ordem.map(i => todas.find(w => id(w) === i)).filter(Boolean);
    if (!L.length) return;
    L.forEach(w => { if (w.maximizeMode) w.setMaximize(false, false); });
    const a = workspace.clientArea(KWin.MaximizeArea, workspace.activeScreen, workspace.currentDesktop);
    const box = { x: a.x + GAP, y: a.y + GAP, width: a.width - 2 * GAP, height: a.height - 2 * GAP };
    let P = L.filter(w => prioridade(w) === 1);
    let S = L.filter(w => prioridade(w) > 1).sort((x, y) => prioridade(x) - prioridade(y));
    if (!P.length) {
        const m = Math.min(...S.map(prioridade));
        P = S.filter(w => prioridade(w) === m);
        S = S.filter(w => !P.includes(w));
    }
    if (!S.length) return dividir(P, box);
    if (box.width >= 900) {
        const sw = Math.round(box.width * (S.some(w => prioridade(w) === 2) ? 0.36 : 0.3));
        dividir(P, { x: box.x, y: box.y, width: box.width - sw - GAP, height: box.height });
        empilhar(S, { x: box.x + box.width - sw, y: box.y, width: sw, height: box.height }, false);
    } else {
        const sh = Math.round(box.height * 0.36);
        dividir(P, { x: box.x, y: box.y, width: box.width, height: box.height - sh - GAP });
        empilhar(S, { x: box.x, y: box.y + box.height - sh, width: box.width, height: sh }, true);
    }
}
function aoSoltar(w) {
    if (!ligado || !ordem.includes(id(w))) return;
    const p = workspace.cursorPos;
    const alvo = ordem.map(porId).filter(Boolean).find(o => {
        const g = o.frameGeometry;
        return id(o) !== id(w) && p.x >= g.x && p.x <= g.x + g.width && p.y >= g.y && p.y <= g.y + g.height;
    });
    if (alvo) {
        const a = ordem.indexOf(id(w)), b = ordem.indexOf(id(alvo)), pa = prioridade(w), pb = prioridade(alvo);
        ordem[a] = id(alvo); ordem[b] = id(w);
        manual[id(w)] = pb; manual[id(alvo)] = pa;
    }
    organizar();
}
function conectar(w) {
    if (!w || ligadas[id(w)]) return;
    ligadas[id(w)] = true;
    w.interactiveMoveResizeFinished.connect(() => aoSoltar(w));
    w.minimizedChanged.connect(organizar);
    w.fullScreenChanged.connect(organizar);
    w.desktopsChanged.connect(organizar);
    w.outputChanged.connect(organizar);
}

workspace.windowList().forEach(conectar);
workspace.windowAdded.connect(w => { conectar(w); organizar(); });
workspace.windowRemoved.connect(w => {
    const i = id(w);
    ordem = ordem.filter(x => x !== i);
    delete manual[i]; delete antes[i]; delete ligadas[i];
    organizar();
});
workspace.currentDesktopChanged.connect(organizar);

function aviso(texto) {
    callDBus("org.kde.plasmashell", "/org/kde/osdService", "org.kde.osdService", "showText", "sug-logo", texto);
}
registerShortcut("SUG Mosaico", "SUG: organizar as janelas em mosaico", "Meta+T", () => {
    ligado = !ligado;
    aviso(ligado ? "Mosaico ligado" : "Mosaico desligado");
    callDBus("org.sug.Shell", "/Shell", "org.sug.Shell", "mosaico", ligado);
    if (ligado) {
        workspace.windowList().filter(entra).forEach(w => {
            const g = w.frameGeometry;
            antes[id(w)] = { x: g.x, y: g.y, width: g.width, height: g.height };
        });
        organizar();
    } else {
        Object.keys(antes).forEach(i => { const w = porId(i); if (w) por(w, antes[i]); delete antes[i]; });
        Object.keys(manual).forEach(i => delete manual[i]);
    }
});
registerShortcut("SUG Mosaico Principal", "SUG: janela atual vira principal no mosaico", "Meta+Shift+Up", () => {
    const w = workspace.activeWindow; if (w) { manual[id(w)] = 1; organizar(); }
});
registerShortcut("SUG Mosaico Apoio", "SUG: janela atual vira apoio no mosaico", "Meta+Shift+Down", () => {
    const w = workspace.activeWindow; if (w) { manual[id(w)] = 3; organizar(); }
});
