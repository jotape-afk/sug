pragma Singleton
// Estado da interface: wallpapers, janelas abertas, uso do PC, apps do menu e o que está aberto.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: e

    // ---- wallpapers ----
    property var walls: []                 // [{nome, imagem, mini, meu}]
    property string wallImagem: ""         // caminho da imagem atual
    property string transicao: "circulo"   // a escolhida pela pessoa
    property string transicaoAgora: "circulo"
    property real origemX: 0.5
    property real origemY: 0.5
    property rect cartao: Qt.rect(0, 0, 0, 0)
    property var paletas: ({})
    readonly property int wallIdx: walls.findIndex(w => w.imagem === wallImagem)
    readonly property url wallUrl: wallImagem ? "file://" + encodeURI(wallImagem) : ""

    // ---- o que está aberto ----
    property bool menuAberto: false
    property bool carrosselAberto: false

    // ---- janelas (vindas do KWin) ----
    property var janelas: []

    // ---- uso do PC ----
    property var uso: ({ cpu: null, gpu: null, ram: null, ramTotal: null, temp: null })

    // ---- apps ----
    property var apps: []
    property var recentes: []
    readonly property var appPorId: { const m = {}; apps.forEach(a => m[a.id] = a); return m }
    property var fixados: ["org.kde.dolphin", "org.mozilla.firefox", "firefox", "steam", "com.valvesoftware.Steam", "org.kde.konsole", "sug-tarefas", "systemsettings"]
    // a ordem da grade do menu (o primeiro que existir de cada linha)
    readonly property var preferidos: [
        ["org.kde.dolphin"], ["org.mozilla.firefox", "firefox"], ["steam", "com.valvesoftware.Steam"], ["org.kde.konsole"],
        ["sug-tarefas", "io.missioncenter.MissionCenter"], ["systemsettings", "org.kde.systemsettings"], ["sug-carrossel"],
        ["org.kde.elisa", "com.spotify.Client", "spotify"], ["org.kde.gwenview"], ["org.kde.kate", "org.kde.kwrite"],
        ["libreoffice-writer", "org.libreoffice.LibreOffice.writer"], ["org.kde.discover", "io.github.kolunmi.Bazaar"], ["net.lutris.Lutris", "lutris"],
        ["com.heroicgameslauncher.hgl"], ["org.kde.spectacle"], ["org.kde.ark"], ["org.kde.kcalc", "org.kde.kalk"], ["sug-windows"]]
    readonly property var grade: preferidos.map(l => l.find(i => appPorId[i])).filter(i => i).map(i => appPorId[i])
    readonly property var barraFixos: {
        const vistos = {}, r = []
        fixados.forEach(i => { const a = appPorId[i]; if (a && !vistos[a.nome]) { vistos[a.nome] = 1; r.push(a) } })
        return r
    }

    // ícones do protótipo pros apps que ele tinha
    readonly property var iconesSug: ({
        "org.kde.dolphin": "files", "org.kde.konsole": "term", "org.kde.elisa": "music", "sug-tarefas": "monitor",
        "io.missioncenter.MissionCenter": "monitor", "systemsettings": "settings", "org.kde.systemsettings": "settings",
        "org.kde.kate": "notes", "org.kde.kwrite": "notes", "sug-carrossel": "walls", "org.kde.gwenview": "view", "sug-windows": "win"
    })
    function icone(id, nomeIcone) {
        const k = iconesSug[id]
        if (k) return Qt.resolvedUrl("icones/" + k + ".svg")
        return "image://icon/" + (nomeIcone || id || "application-x-executable")
    }

    // ---- caminhos ----
    readonly property string casa: Quickshell.env("HOME") || "/tmp"
    readonly property string usuario: Quickshell.env("USER") || "você"
    readonly property string pastaConf: (Quickshell.env("XDG_CONFIG_HOME") || casa + "/.config") + "/sug"

    // ---- comandos ----
    function rodar(cmd) { Quickshell.execDetached(cmd) }
    function sh(texto) { Quickshell.execDetached(["sh", "-c", texto]) }
    function abrirApp(a) { if (a && a.arquivo) rodar(["sh", "-c", 'gio launch "$1" || kioclient exec "$1"', "sug", a.arquivo]) }
    function atalhoKwin(nome) { rodar(["gdbus", "call", "--session", "--dest", "org.kde.kglobalaccel", "--object-path", "/component/kwin", "--method", "org.kde.kglobalaccel.Component.invokeShortcut", nome]) }
    function janela(acao, id) { if (ponte.running) ponte.write(acao + " " + id + "\n") }

    // ---- trocar wallpaper ----
    function aplicarWall(caminho, trans, x, y, rect) {
        if (!caminho) return
        transicaoAgora = trans || (transicao === "aleatoria" ? ["circulo", "onda", "deslizar", "esmaecer"][Math.floor(Math.random() * 4)] : transicao)
        origemX = x === undefined ? 0.5 : x
        origemY = y === undefined ? 0.5 : y
        cartao = rect || Qt.rect(0, 0, 0, 0)
        wallImagem = caminho
        salvar()
    }
    function passo(d, x, y) {
        if (!walls.length) return
        const i = wallIdx < 0 ? 0 : wallIdx
        aplicarWall(walls[(i + d + walls.length) % walls.length].imagem, undefined, x === undefined ? 0.5 : x, y === undefined ? 1 : y)
    }
    function mudarTransicao(t) { transicao = t; salvar() }

    // ---- guardar escolhas ----
    FileView {
        id: conf
        path: e.pastaConf + "/shell.json"
        blockLoading: true
        printErrors: false
    }
    function salvar() {
        conf.setText(JSON.stringify({ wallpaper: e.wallImagem, transicao: e.transicao, paletas: e.paletas }, null, 1))
    }
    function carregar() {
        try {
            const d = JSON.parse(conf.text())
            if (d.transicao) transicao = d.transicao
            if (d.paletas) paletas = d.paletas
            if (d.wallpaper) { transicaoAgora = "nenhuma"; wallImagem = d.wallpaper }
        } catch (x) {}
    }

    // ---- ponte com o sistema ----
    Process {
        id: ponte
        command: ["/usr/libexec/sug/ponte"]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: (linha) => {
                let m
                try { m = JSON.parse(linha) } catch (x) { return }
                if (m.tipo === "janelas") e.janelas = m.lista
                else if (m.tipo === "uso") e.uso = m
                else if (m.tipo === "menu") { e.carrosselAberto = false; e.menuAberto = !e.menuAberto }
                else if (m.tipo === "carrossel") { e.menuAberto = false; e.carrosselAberto = !e.carrosselAberto }
                else if (m.tipo === "proximo") e.passo(1)
                else if (m.tipo === "anterior") e.passo(-1)
                else if (m.tipo === "erro") console.warn("ponte:", m.msg)
            }
        }
        onExited: reinicia.start()
    }
    Timer { id: reinicia; interval: 2000; onTriggered: ponte.running = true }

    Process {
        id: listaWalls
        command: ["sug-carrossel", "lista"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { e.walls = JSON.parse(this.text) } catch (x) { console.warn("wallpapers:", x) }
                if (!e.wallImagem && e.walls.length) { e.transicaoAgora = "nenhuma"; e.wallImagem = e.walls[0].imagem }
            }
        }
    }
    function recarregarWalls() { listaWalls.running = true }

    Process {
        id: dadosMenu
        command: ["/usr/libexec/sug/menu-dados"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const d = JSON.parse(this.text); e.apps = d.apps; e.recentes = d.recentes } catch (x) { console.warn("menu:", x) }
            }
        }
    }
    function recarregarApps() { dadosMenu.running = true }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", e.pastaConf])
        carregar()
        recarregarWalls()
        recarregarApps()
        // avisa a tela de carregamento do KDE que a área de trabalho já subiu
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.KSplash", "--object-path", "/KSplash", "--method", "org.kde.KSplash.setStage", "desktop"])
    }
    onMenuAbertoChanged: if (menuAberto) recarregarApps()
}
