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
    property bool ajustesAberto: false
    property bool areaAberta: false
    property string painel: ""          // "rapidos" | "central" | ""
    property string ajustesAba: "wall"

    // ---- ajustes (os mesmos do protótipo) ----
    readonly property var padrao: ({
        estilo: "vidro", tema: "escuro", acc: "", pa: 0.66, desfoque: 24, raio: 14, velocidade: 1,
        icones: "vidro", meusIcones: ({}), simbolo: "",
        barra: "flutuante", alinhar: "centro", altura: 52, medidores: true,
        widgets: ({ relogio: true, musica: true, uso: false }),
        prioridades: ({}),
        fixados: [],
        posWidgets: ({}),
        naoPerturbe: false,
        luzNoturna: false,
        protecao: 10,
        sons: true,
        posIcones: ({}),
        boasVindas: false,
        trocarSozinho: 0, vidroNosProgramas: true
    })
    property var cfg: padrao
    property bool carregou: false      // já leu os ajustes salvos (as boas-vindas esperam isso)
    function ajustar(o) {
        const n = Object.assign({}, cfg, o)
        cfg = n
        salvar()
    }
    // os 3 estilos mexem em várias coisas de uma vez, como no protótipo
    function mudarEstilo(k) {
        if (k === "anos2000") ajustar({ estilo: k, barra: "colada", alinhar: "esquerda", raio: 10, tema: "claro", pa: 0.86, icones: "aqua", altura: 56 })
        else if (k === "solido") ajustar({ estilo: k })
        else ajustar({ estilo: k, barra: "flutuante", alinhar: "centro", raio: 14, tema: "escuro", pa: 0.66, icones: "vidro", altura: 52 })
    }

    // ---- janelas (vindas do KWin) ----
    property var janelas: []

    // ---- uso do PC ----
    property var uso: ({ cpu: null, gpu: null, ram: null, ramTotal: null, temp: null })

    // ---- apps ----
    property var apps: []
    property var recentes: []
    readonly property var appPorId: { const m = {}; apps.forEach(a => m[a.id] = a); return m }
    // apps fixados na barra (a pessoa fixa, desafixa e reordena; fica salvo nos ajustes)
    readonly property var fixadosPadrao: ["org.kde.dolphin", "org.mozilla.firefox", "firefox", "steam", "com.valvesoftware.Steam", "org.kde.konsole", "sug-tarefas", "sug-ajustes"]
    readonly property var fixados: cfg.fixados && cfg.fixados.length ? cfg.fixados : fixadosPadrao
    function fixar(id) { if (!id) return; const L = barraFixos.map(a => a.id); if (L.indexOf(id) < 0) L.push(id); ajustar({ fixados: L }) }
    function desafixar(id) { ajustar({ fixados: barraFixos.map(a => a.id).filter(x => x !== id) }) }
    function moverFixado(de, para) {
        const L = barraFixos.map(a => a.id)
        if (de < 0 || de >= L.length) return
        para = Math.max(0, Math.min(L.length - 1, para))
        if (de === para) return
        const [x] = L.splice(de, 1); L.splice(para, 0, x)
        ajustar({ fixados: L })
    }
    // prévia ao passar o mouse e menu do botão direito nos ícones da barra
    property var dica: null              // {x, grupo}
    property var menuApp: null           // {x, grupo}
    function mostrarDica(g, x) { if (!menuApp) dica = { x: x, grupo: g } }
    function esconderDica() { dica = null }
    property bool dicaComMouse: false
    // a ordem da grade do menu (o primeiro que existir de cada linha)
    readonly property var preferidos: [
        ["sug-arquivos", "org.kde.dolphin"], ["org.mozilla.firefox", "firefox"], ["steam", "com.valvesoftware.Steam"], ["org.kde.konsole"],
        ["sug-tarefas", "io.missioncenter.MissionCenter"], ["sug-ajustes"], ["sug-carrossel"],
        ["org.kde.elisa", "com.spotify.Client", "spotify"], ["sug-imagens", "org.kde.gwenview"], ["sug-notas"],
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
        "org.kde.dolphin": "files", "sug-arquivos": "files", "sug-imagens": "view", "org.kde.konsole": "term", "org.kde.elisa": "music", "sug-tarefas": "monitor",
        "io.missioncenter.MissionCenter": "monitor", "sug-ajustes": "settings", "sug-notas": "notes",
        "org.kde.kate": "notes", "org.kde.kwrite": "notes", "sug-carrossel": "walls", "org.kde.gwenview": "view", "sug-windows": "win"
    })
    function icone(id, nomeIcone) {
        const k = iconesSug[id]
        if (k) return Tema.iconeSug(k)
        return "image://icon/" + (nomeIcone || id || "application-x-executable")
    }

    // ---- caminhos ----
    readonly property string casa: Quickshell.env("HOME") || "/tmp"
    readonly property string usuario: Quickshell.env("USER") || "você"
    property string versao: "0.13"
    FileView { id: arqVersao; path: "/usr/share/sug/versao"; blockLoading: true; printErrors: false; onLoaded: e.versao = text().trim() || e.versao }
    readonly property string pastaConf: (Quickshell.env("XDG_CONFIG_HOME") || casa + "/.config") + "/sug"

    // ---- comandos ----
    function rodar(cmd) { Quickshell.execDetached(cmd) }
    function sh(texto) { Quickshell.execDetached(["sh", "-c", texto]) }
    function abrirApp(a) {
        if (!a) return
        if (a.id === "sug-ajustes") { menuAberto = false; ajustesAberto = true; return }
        if (a.id === "sug-notas") { menuAberto = false; abrirNota(""); return }
        if (a.id === "sug-arquivos") { menuAberto = false; abrirExplorador(""); return }
        if (a.id === "sug-imagens") { menuAberto = false; abrirImagem(""); return }
        if (a.id === "sug-tarefas") { menuAberto = false; tarefasAberto = true; return }
        if (a.arquivo) rodar(["sh", "-c", 'gio launch "$1" || kioclient exec "$1"', "sug", a.arquivo])
    }
    // desfoque de verdade (Quickshell 0.3 + KWin): o vidro mostra o que está atrás, não só o wallpaper
    readonly property bool desfoqueReal: Quickshell.env("SUG_DESFOQUE_REAL") === "1"
    function atalhoKwin(nome) { rodar(["gdbus", "call", "--session", "--dest", "org.kde.kglobalaccel", "--object-path", "/component/kwin", "--method", "org.kde.kglobalaccel.Component.invokeShortcut", nome]) }
    function janela(acao, id) { if (ponte.running) ponte.write(acao + " " + id + "\n") }
    // ---- layouts de janela (Meta+Z ou arrastar pro topo) ----
    signal layoutsEvento(var d)
    property bool mosaicoLigado: false
    // os layouts do protótipo: cada zona é [x, y, largura, altura] em frações da tela
    readonly property var layouts: [
        [[0, 0, .5, 1], [.5, 0, .5, 1]],
        [[0, 0, .66, 1], [.66, 0, .34, 1]],
        [[0, 0, .5, 1], [.5, 0, .5, .5], [.5, .5, .5, .5]],
        [[0, 0, 1 / 3, 1], [1 / 3, 0, 1 / 3, 1], [2 / 3, 0, 1 / 3, 1]],
        [[0, 0, .5, .5], [.5, 0, .5, .5], [0, .5, .5, .5], [.5, .5, .5, .5]],
        [[0, 0, .25, 1], [.25, 0, .5, 1], [.75, 0, .25, 1]]
    ]
    function encaixar(id, z) { janela("encaixar", id + " " + z.map(v => v.toFixed(4)).join(" ")) }
    function iconeDaJanela(j) { const a = appPorId[j.app]; return icone(j.app, a ? a.icone : (j.app || j.classe)) }

    // ---- trocar wallpaper ----
    function aplicarWall(caminho, trans, x, y, rect) {
        if (!caminho) return
        transicaoAgora = trans || (transicao === "aleatoria" ? ["circulo", "onda", "deslizar", "esmaecer"][Math.floor(Math.random() * 4)] : transicao)
        origemX = x === undefined ? 0.5 : x
        origemY = y === undefined ? 0.5 : y
        cartao = rect || Qt.rect(0, 0, 0, 0)
        wallImagem = caminho
        salvar()
        // a tela de bloqueio usa o mesmo wallpaper
        rodar(["sh", "-c", 'kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image && kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "$1"', "sug", "file://" + caminho])
    }
    function passo(d, x, y) {
        if (!walls.length) return
        const i = wallIdx < 0 ? 0 : wallIdx
        aplicarWall(walls[(i + d + walls.length) % walls.length].imagem, undefined, x === undefined ? 0.5 : x, y === undefined ? 1 : y)
    }
    function mudarTransicao(t) { transicao = t; salvar() }
    // onde cada widget fica (se a pessoa arrastou); senão, a posição padrão do protótipo
    function posWidget(nome, xp, yp) { const p = (cfg.posWidgets || {})[nome]; return p ? Qt.point(p.x, p.y) : Qt.point(xp, yp) }
    function guardarPosWidget(nome, p) { const m = Object.assign({}, cfg.posWidgets || {}); m[nome] = { x: p.x, y: p.y }; ajustar({ posWidgets: m }) }
    // prioridade de um app no mosaico (Win+T): vai pro kwinrc, onde o script do mosaico lê
    function mudarPrioridade(id, v) {
        const p = Object.assign({}, cfg.prioridades || {})
        p[String(id).toLowerCase()] = v
        ajustar({ prioridades: p })
        rodar(["sh", "-c", 'kwriteconfig6 --notify --file kwinrc --group Script-sug-mosaico --key prioridades "$1" && gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure', "sug", JSON.stringify(p)])
    }

    // ---- guardar escolhas ----
    FileView {
        id: conf
        path: e.pastaConf + "/shell.json"
        blockLoading: true
        printErrors: false
    }
    function salvar() {
        conf.setText(JSON.stringify({ wallpaper: e.wallImagem, transicao: e.transicao, paletas: e.paletas, ajustes: e.cfg }, null, 1))
    }
    function carregar() {
        try {
            const d = JSON.parse(conf.text())
            if (d.transicao) transicao = d.transicao
            if (d.paletas) paletas = d.paletas
            if (d.ajustes) cfg = Object.assign({}, padrao, d.ajustes)
            if (d.wallpaper) { transicaoAgora = "nenhuma"; wallImagem = d.wallpaper }
        } catch (x) {}
    }

    // ---- histórico de notificações (central de notificações) ----
    property var avisos: []              // [{app, titulo, corpo, icone, hora}]
    property int avisosNaoLidos: 0
    function guardarAviso(n) {
        if (!cfg.naoPerturbe) som("aviso")
        const d = new Date()
        avisos = [{ app: n.appName || "", titulo: n.summary || n.appName || "", corpo: n.body || "", icone: n.image || n.appIcon || "",
                    hora: Qt.formatTime(d, "hh:mm") }].concat(avisos).slice(0, 50)
        if (painel !== "central") avisosNaoLidos++
    }

    // ---- ajustes rápidos ----
    property bool wifiLigado: true
    property bool temBrilho: false
    property real brilho: 1
    Process {
        id: estadoRapido
        command: ["sh", "-c", 'printf "wifi=%s\n" "$(nmcli -t radio wifi 2>/dev/null)"; if command -v brightnessctl >/dev/null && ls /sys/class/backlight/* >/dev/null 2>&1; then printf "brilho=%s/%s\n" "$(brightnessctl g)" "$(brightnessctl m)"; fi']
        stdout: SplitParser {
            onRead: (l) => {
                if (l.startsWith("wifi=")) e.wifiLigado = l.slice(5).trim() !== "disabled"
                else if (l.startsWith("brilho=")) { const p = l.slice(7).split("/"); e.temBrilho = true; e.brilho = Number(p[0]) / Math.max(1, Number(p[1])) }
            }
        }
    }
    function lerRapidos() { estadoRapido.running = true }
    function ligarWifi(on) { wifiLigado = on; rodar(["nmcli", "radio", "wifi", on ? "on" : "off"]) }
    function mudarBrilho(v) { brilho = v; rodar(["brightnessctl", "-q", "s", Math.max(5, Math.round(v * 100)) + "%"]) }
    function ligarLuzNoturna(on) {
        ajustar({ luzNoturna: on })
        // o KWin só percebe a mudança com --notify (ele vigia o arquivo de configuração)
        rodar(["sh", "-c", 'kwriteconfig6 --notify --file kwinrc --group NightColor --key Mode Constant && kwriteconfig6 --notify --file kwinrc --group NightColor --key NightTemperature 4200 && kwriteconfig6 --notify --file kwinrc --group NightColor --key Active "$1"', "sug", on ? "true" : "false"])
    }
    onPainelChanged: { if (painel === "rapidos") lerRapidos(); som(painel ? "abrir" : "fechar") }
    // som de abertura: uma vez por sessão, quando a interface sobe
    onCarregouChanged: if (carregou && cfg.sons !== false) {
        const arq = "/usr/share/sounds/" + (Tema.y2k ? "sug-2000" : "sug") + "/stereo/desktop-login.wav"
        rodar(["sh", "-c", 'm="${XDG_RUNTIME_DIR:-/tmp}/sug-abriu"; [ -e "$m" ] && exit 0; touch "$m"; pw-play "$1" 2>/dev/null || paplay "$1" 2>/dev/null', "sug", arq])
    }

    // ---- bloco de notas: cada nota aberta é uma janela ----
    property var notas: []                       // [{id, caminho}]
    property string pastaDocumentos: casa + "/Documentos"
    property string pastaMesa: ""               // a pasta "Área de Trabalho" de verdade
    Process {
        running: true
        command: ["sh", "-c", 'd=$(xdg-user-dir DESKTOP 2>/dev/null); [ -n "$d" ] && [ "$d" != "$HOME" ] || d="$HOME/Área de Trabalho"; mkdir -p "$d"; echo "$d"']
        stdout: StdioCollector { onStreamFinished: { const d = this.text.trim(); if (d) e.pastaMesa = d } }
    }
    readonly property string pastaNotas: pastaDocumentos + "/Notas"
    property int _proxNota: 1
    function abrirNota(caminho) {
        if (caminho) { const ja = notas.find(x => x.caminho === caminho); if (ja) return }
        notas = notas.concat([{ id: _proxNota++, caminho: caminho || "" }])
    }
    function fecharNota(id) { notas = notas.filter(x => x.id !== id) }

    // ---- apps do SUG: explorador, imagens e gerenciador de tarefas ----
    property var exploradores: []                // [{id, pasta}]
    property var visualizadores: []              // [{id, arquivo}]
    property bool tarefasAberto: false
    property int _proxJanela: 1
    function abrirExplorador(pasta) { exploradores = exploradores.concat([{ id: _proxJanela++, pasta: pasta || casa }]) }
    function fecharExplorador(id) { exploradores = exploradores.filter(x => x.id !== id) }
    function abrirImagem(arquivo) {
        if (!arquivo) arquivo = wallImagem
        visualizadores = visualizadores.concat([{ id: _proxJanela++, arquivo: arquivo || "" }])
    }
    function fecharImagem(id) { visualizadores = visualizadores.filter(x => x.id !== id) }
    // abrir um arquivo do jeito do SUG: pasta no explorador, foto no visualizador, texto no bloco de notas
    readonly property var extImagem: ["png", "jpg", "jpeg", "webp", "gif", "bmp", "avif", "svg"]
    function abrirArquivo(caminho, ehPasta) {
        if (ehPasta) { abrirExplorador(caminho); return }
        const ext = (caminho.split("/").pop().split(".").pop() || "").toLowerCase()
        if (extImagem.indexOf(ext) >= 0) { abrirImagem(caminho); return }
        if (ext === "txt" || ext === "md" || ext === "log") { abrirNota(caminho); return }
        rodar(["sh", "-c", 'kioclient exec "$1" || xdg-open "$1"', "sug", caminho])
    }
    // "área de transferência" de arquivos, a mesma pro explorador e pra área de trabalho
    property var arqClip: ({ cams: [], cortar: false })
    function copiarArquivos(cams, cortar) {
        arqClip = { cams: cams.slice(), cortar: !!cortar }
        rodar(["sh", "-c", 'for f in "$@"; do printf "file://%s\r\n" "$f"; done | wl-copy --type text/uri-list', "sug"].concat(cams))
    }
    function colarArquivos(pasta) {
        if (!arqClip.cams.length || !pasta) return
        if (arqClip.cortar) { rodar(["mv", "-n", "--"].concat(arqClip.cams).concat([pasta + "/"])); arqClip = { cams: [], cortar: false } }
        else rodar(["sh", "-c", 'd="$1"; shift; for f in "$@"; do n=$(basename "$f"); a="$d/$n"; if [ -e "$a" ]; then b="${n%.*}"; x="${n#"$b"}"; k=2; while [ -e "$d/$b ($k)$x" ]; do k=$((k+1)); done; a="$d/$b ($k)$x"; fi; cp -r -- "$f" "$a"; done', "sug", pasta].concat(arqClip.cams))
    }
    // pastas pessoais (Downloads, Imagens...) com os nomes de verdade
    property var pastasXdg: ({})
    Process {
        running: true
        command: ["sh", "-c", 'for k in DESKTOP DOCUMENTS DOWNLOAD PICTURES MUSIC VIDEOS; do printf "%s=%s\n" "$k" "$(xdg-user-dir $k 2>/dev/null)"; done']
        stdout: StdioCollector { onStreamFinished: { const m = {}; this.text.trim().split("\n").forEach(l => { const i = l.indexOf("="); if (i > 0) m[l.slice(0, i)] = l.slice(i + 1) }); e.pastasXdg = m } }
    }
    Process {
        id: docs
        command: ["sh", "-c", 'd=$(xdg-user-dir DOCUMENTS 2>/dev/null); [ -n "$d" ] && [ "$d" != "$HOME" ] || d="$HOME/Documentos"; mkdir -p "$d/Notas"; echo "$d"']
        stdout: StdioCollector { onStreamFinished: { const d = this.text.trim(); if (d) e.pastaDocumentos = d } }
    }
    Process {
        id: escolherNotaP
        command: ["kdialog", "--title", "Abrir no bloco de notas", "--getopenfilename", e.pastaNotas, "text/plain"]
        stdout: StdioCollector { onStreamFinished: { const f = this.text.trim(); if (f) e.abrirNota(f) } }
    }
    function escolherNota() { escolherNotaP.running = true }

    // ---- área de transferência (Win+V): últimas 25 coisas copiadas, as fixadas ficam ----
    property var copias: []          // [{t: texto, pin: bool}]
    FileView { id: arqArea; path: (Quickshell.env("XDG_STATE_HOME") || e.casa + "/.local/state") + "/sug/area.json"; blockLoading: true; printErrors: false }
    function guardarCopia(t) {
        if (!t || !t.trim()) return
        const L = copias.filter(c => c.t !== t)
        const fix = L.filter(c => c.pin), resto = L.filter(c => !c.pin)
        const velho = copias.find(c => c.t === t)
        const novo = { t: t, pin: !!(velho && velho.pin) }
        copias = novo.pin ? [novo].concat(fix.filter(c => c !== novo), resto).slice(0, 40) : fix.concat([novo], resto).slice(0, Math.max(25, fix.length + 1))
        salvarArea()
    }
    function usarCopia(c) { areaAberta = false; rodar(["sh", "-c", 'printf "%s" "$1" | wl-copy', "sug", c.t]) }
    function fixarCopia(i) { const L = copias.slice(); L[i] = { t: L[i].t, pin: !L[i].pin }; copias = L.filter(c => c.pin).concat(L.filter(c => !c.pin)); salvarArea() }
    function apagarCopia(i) { const L = copias.slice(); L.splice(i, 1); copias = L; salvarArea() }
    function limparCopias() { copias = copias.filter(c => c.pin); salvarArea() }
    function salvarArea() { rodar(["mkdir", "-p", (Quickshell.env("XDG_STATE_HOME") || e.casa + "/.local/state") + "/sug"]); arqArea.setText(JSON.stringify(copias)) }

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
                else if (m.tipo === "copiado") e.guardarCopia(m.texto)
                else if (m.tipo === "notas") e.abrirNota(m.arquivo || "")
                else if (m.tipo === "area") { e.menuAberto = false; e.carrosselAberto = false; e.areaAberta = !e.areaAberta }
                else if (m.tipo === "ajustes") { e.menuAberto = false; e.ajustesAberto = true }
                else if (m.tipo === "proximo") e.passo(1)
                else if (m.tipo === "anterior") e.passo(-1)
                else if (m.tipo === "arquivos") e.abrirExplorador(m.caminho || "")
                else if (m.tipo === "imagens") e.abrirImagem(m.caminho || "")
                else if (m.tipo === "tarefas") e.tarefasAberto = true
                else if (m.tipo === "layouts") { if (!e.mosaicoLigado) e.layoutsEvento(m.d) }
                else if (m.tipo === "mosaico") e.mosaicoLigado = m.ligado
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

    // trocar o wallpaper sozinho de tempos em tempos
    Timer {
        interval: Math.max(5, e.cfg.trocarSozinho) * 1000
        running: e.cfg.trocarSozinho > 0
        repeat: true
        onTriggered: e.passo(1, 0.5, 0.5)
    }

    // "Adicionar foto": seletor de arquivos do KDE e cópia pro carrossel
    Process {
        id: escolherFotos
        command: ["sh", "-c", 'f=$(kdialog --title "Fotos pro carrossel" --getopenfilename "$HOME" "image/jpeg image/png image/webp image/avif" --multiple --separate-output) && [ -n "$f" ] && printf "%s\\n" "$f" | while IFS= read -r a; do sug-carrossel adicionar "$a"; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const L = this.text.trim().split("\n").filter(x => x)
                e.recarregarWalls()
                if (L.length) e.aplicarWall(L[L.length - 1], undefined, 0.5, 0.5)
            }
        }
    }
    function adicionarFotos() { escolherFotos.running = true }
    // "Usar como wallpaper" num arquivo da área de trabalho: põe no carrossel e aplica
    Process {
        id: usarFoto
        property real ox: 0.5
        property real oy: 0.5
        stdout: StdioCollector { onStreamFinished: { const L = this.text.trim().split("\n").filter(x => x); e.recarregarWalls(); if (L.length) e.aplicarWall(L[L.length - 1], undefined, usarFoto.ox, usarFoto.oy) } }
    }
    function usarComoWallpaper(arquivo, ox, oy) { usarFoto.ox = ox === undefined ? 0.5 : ox; usarFoto.oy = oy === undefined ? 0.5 : oy; usarFoto.command = ["sug-carrossel", "adicionar", arquivo]; usarFoto.running = true }

    // escolher uma imagem (ícone, símbolo) e guardar uma cópia em ~/.config/sug/icones
    property var _depoisDaImagem: null
    Process {
        id: escolherImagem
        property string nome: ""
        command: ["sh", "-c", 'f=$(kdialog --title "Escolha uma imagem" --getopenfilename "$HOME" "image/png image/svg+xml image/jpeg image/webp") && [ -n "$f" ] && mkdir -p "$1" && d="$1/$2.${f##*.}" && cp -f "$f" "$d" && echo "$d"', "sh", e.pastaConf + "/icones", nome]
        stdout: StdioCollector { onStreamFinished: { const d = this.text.trim(); if (d && e._depoisDaImagem) e._depoisDaImagem(d) } }
    }
    function escolherImagemPara(nome, depois) { _depoisDaImagem = depois; escolherImagem.nome = nome + "-" + Date.now(); escolherImagem.running = true }

    // escolher uma cor
    Process {
        id: escolherCor
        command: ["kdialog", "--title", "Cor de destaque", "--getcolor", "--default", Tema.hex(Tema.acc)]
        stdout: StdioCollector { onStreamFinished: { const c = this.text.trim(); if (/^#[0-9a-fA-F]{6}$/.test(c)) e.ajustar({ acc: c }) } }
    }
    function escolherOutraCor() { escolherCor.running = true }

    // logo do terminal (o desenho em ASCII que aparece quando o terminal abre)
    FileView { id: logoArq; path: e.pastaConf + "/logo.txt"; blockLoading: true; printErrors: false }
    function logoAtual() { const t = logoArq.text(); return t || "" }
    function salvarLogo(t) { if (t.trim()) logoArq.setText(t); else rodar(["rm", "-f", e.pastaConf + "/logo.txt"]) }

    // visual das janelas e dos programas do KDE (vidro, cores do tema) — com um respiro pra não repetir a cada mudança
    Timer {
        id: visualJanelas
        interval: 1500
        onTriggered: e.rodar(["/usr/libexec/sug/visual", JSON.stringify({
            estilo: e.cfg.estilo, claro: e.cfg.tema === "claro", acc: Tema.hex(Tema.acc), onacc: Tema.hex(Tema.onacc),
            pnl: Tema.hex(Tema.pnl), pa: Tema.pa, raio: e.cfg.raio, raioJanela: 0, kvantum: e.cfg.vidroNosProgramas,
            desfoque: e.cfg.desfoque, velocidade: e.cfg.velocidade })])
    }
    function atualizarJanelas() { visualJanelas.restart() }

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
        carregou = true
        docs.running = true
        try { copias = JSON.parse(arqArea.text() || "[]") } catch (x) { copias = [] }
        recarregarWalls()
        recarregarApps()
        // avisa a tela de carregamento do KDE que a área de trabalho já subiu
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.KSplash", "--object-path", "/KSplash", "--method", "org.kde.KSplash.setStage", "desktop"])
    }
    onMenuAbertoChanged: { if (menuAberto) recarregarApps(); som(menuAberto ? "menu" : "fechar") }
    // ---- sons da interface (temas "sug" e "sug-2000" em /usr/share/sounds) ----
    readonly property var arqSons: ({ abrir: "sug-abrir", fechar: "sug-fechar", menu: "sug-menu", aviso: "message-new-instant", lixeira: "trash-empty", abertura: "desktop-login", foto: "screen-capture" })
    property real _ultimoSom: 0
    function som(k, mesmoDesligado) {
        if (!mesmoDesligado && (cfg.sons === false || !carregou)) return
        const agora = Date.now()
        if (!mesmoDesligado && agora - _ultimoSom < 90) return     // dois sons colados viram um
        _ultimoSom = agora
        const arq = "/usr/share/sounds/" + (Tema.y2k ? "sug-2000" : "sug") + "/stereo/" + (arqSons[k] || k) + ".wav"
        rodar(["sh", "-c", 'pw-play "$1" 2>/dev/null || paplay "$1" 2>/dev/null', "sug", arq])
    }
    onCarrosselAbertoChanged: som(carrosselAberto ? "abrir" : "fechar")
    onAjustesAbertoChanged: som(ajustesAberto ? "abrir" : "fechar")
    onAreaAbertaChanged: som(areaAberta ? "abrir" : "fechar")
}
