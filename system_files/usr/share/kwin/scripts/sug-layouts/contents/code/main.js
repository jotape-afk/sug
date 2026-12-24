// Layouts de janela do SUG (como no Windows 11). Este script só avisa a interface do SUG:
//  - enquanto uma janela é arrastada perto do topo da tela (a interface mostra a barra de layouts);
//  - quando aperta Meta+Z (a interface mostra os layouts perto da janela).
// Quem encaixa a janela no lugar é a ponte do SUG (/usr/libexec/sug/ponte), depois que a pessoa escolhe.
// Na sessão do KDE normal ninguém escuta e as chamadas só se perdem.

const PERTO = 260;          // a partir de quantos pixels do topo começa a avisar
let arrastando = null;
let avisouPerto = false;

function area(w) {
    const a = workspace.clientArea(KWin.MaximizeArea, w);
    return { x: a.x, y: a.y, w: a.width, h: a.height };
}
function quadro(w) {
    const g = w.frameGeometry;
    return { x: g.x, y: g.y, w: g.width, h: g.height };
}
function avisar(fase, w) {
    const c = workspace.cursorPos;
    callDBus("org.sug.Shell", "/Shell", "org.sug.Shell", "layouts", JSON.stringify({
        fase: fase, id: String(w.internalId), x: c.x, y: c.y, area: area(w), janela: quadro(w)
    }));
}
function serve(w) {
    return w && w.normalWindow && !w.specialWindow && w.moveable && !w.fullScreen;
}
function ligar(w) {
    if (!serve(w)) return;
    w.interactiveMoveResizeStarted.connect(() => {
        if (!w.move) return;
        arrastando = w; avisouPerto = false;
    });
    w.interactiveMoveResizeStepped.connect(() => {
        if (arrastando !== w) return;
        const perto = workspace.cursorPos.y - area(w).y < PERTO;
        // só manda mensagem perto do topo (e uma última ao sair de perto)
        if (perto || avisouPerto) avisar(perto ? "passo" : "longe", w);
        avisouPerto = perto;
    });
    w.interactiveMoveResizeFinished.connect(() => {
        if (arrastando !== w) return;
        if (avisouPerto) avisar("fim", w);
        arrastando = null; avisouPerto = false;
    });
}

workspace.windowList().forEach(ligar);
workspace.windowAdded.connect(ligar);

registerShortcut("SUG Layouts", "SUG: layouts pra janela atual", "Meta+Z", () => {
    const w = workspace.activeWindow;
    if (serve(w)) avisar("atalho", w);
});
