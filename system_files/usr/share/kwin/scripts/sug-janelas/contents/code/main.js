// Manda a lista de janelas abertas pra barra do SUG (serviço org.sug.Shell, da /usr/libexec/sug/ponte).
// Na sessão do KDE normal ninguém escuta e as chamadas só se perdem.
var pendente = false;

function lista() {
    var L = [];
    var ws = workspace.windowList();
    for (var i = 0; i < ws.length; i++) {
        var w = ws[i];
        if (!w.normalWindow || w.skipTaskbar || w.specialWindow) continue;
        L.push({
            id: String(w.internalId),
            titulo: w.caption,
            app: w.desktopFileName || "",
            classe: w.resourceClass ? String(w.resourceClass) : "",
            min: w.minimized,
            ativa: w === workspace.activeWindow
        });
    }
    return L;
}

function enviar() {
    if (pendente) return;
    pendente = true;
    // junta várias mudanças seguidas numa mensagem só
    var t = new QTimer();
    t.singleShot = true;
    t.interval = 30;
    t.timeout.connect(function () {
        pendente = false;
        callDBus("org.sug.Shell", "/Shell", "org.sug.Shell", "janelas", JSON.stringify(lista()));
    });
    t.start();
}

function ligar(w) {
    if (!w) return;
    w.captionChanged.connect(enviar);
    w.minimizedChanged.connect(enviar);
    if (w.desktopFileNameChanged) w.desktopFileNameChanged.connect(enviar);
    if (w.skipTaskbarChanged) w.skipTaskbarChanged.connect(enviar);
}

var todas = workspace.windowList();
for (var i = 0; i < todas.length; i++) ligar(todas[i]);
workspace.windowAdded.connect(function (w) { ligar(w); enviar(); });
workspace.windowRemoved.connect(enviar);
workspace.windowActivated.connect(enviar);
enviar();
