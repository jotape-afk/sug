// Carrossel de wallpapers do protótipo: cartões grandes no centro, encolhendo pras pontas,
// tudo andando com suavização. Enter ou clique aplica, e a foto cresce até virar o wallpaper.
import QtQuick
import QtQuick.Effects
import Quickshell.Io

Item {
    id: w
    property bool aberto: false
    readonly property bool animando: aberto || (saindo > 0 && fora < 1)
    property var walls: Estado.walls
    property int n: walls.length
    property real to: 0
    property real pos: 0
    property real t0: 0
    property real agora: 0
    property real saindo: 0
    property real entrada: 0
    property real fora: 0
    property real acc: 0
    readonly property real sp: Tema.velocidade
    readonly property real bw: Math.min(190, width * 0.2)
    readonly property real bh: Math.min(430, height * 0.46)
    readonly property real gp: 9
    property int escolhido: -1
    focus: true

    function cl(v, a, b) { return Math.max(a, Math.min(b, v)) }
    function ir(i) { to = cl(i, 0, n) }
    function sc(i) { return Math.max(0.34, 1 - Math.abs(i - pos) * 0.115) }
    function e3(t) { return 1 - Math.pow(1 - t, 3) }
    function fechar() { if (!saindo) saindo = Date.now(); Estado.carrosselAberto = false }
    function aplicar(i) {
        if (i === n) { escolher.running = true; fechar(); return }
        const c = cartoes.itemAt(i), s = c.scale
        const r = Qt.rect(c.x + c.width * (1 - s) / 2, c.y + c.height * (1 - s) / 2, c.width * s, c.height * s)
        escolhido = i
        Estado.aplicarWall(walls[i].imagem, "cartao", (r.x + r.width / 2) / width, (r.y + r.height / 2) / height, r)
        fechar()
    }

    onAbertoChanged: {
        if (aberto) {
            to = pos = cl(Estado.wallIdx < 0 ? 0 : Estado.wallIdx, 0, n)
            t0 = agora = Date.now(); saindo = 0; fora = 0; escolhido = -1; acc = 0
            forceActiveFocus()
        } else if (!saindo) saindo = Date.now()
    }

    FrameAnimation {
        running: w.animando
        onTriggered: {
            const dt = Math.min(0.064, frameTime)
            w.agora = Date.now()
            w.pos += (w.to - w.pos) * (1 - Math.exp(-dt * 1000 / (120 * w.sp)))
            if (Math.abs(w.to - w.pos) < 0.0008) w.pos = w.to
            w.entrada = Math.min(1, (w.agora - w.t0) / (300 * w.sp))
            w.fora = w.saindo ? w.e3(Math.min(1, (w.agora - w.saindo) / (260 * w.sp))) : 0
        }
    }

    Rectangle { anchors.fill: parent; color: "black"; opacity: 0.48 * w.entrada * (1 - w.fora) }

    readonly property var xs: {
        const X = []; let a = 0
        for (let i = 0; i <= w.n; i++) { const q = w.bw * w.sc(i); X[i] = a + q / 2; a += q + w.gp }
        return X
    }
    readonly property real centro: {
        const X = xs, f = w.cl(Math.floor(w.pos), 0, w.n), u = w.pos - f
        return X[f] + ((X[Math.min(f + 1, w.n)] ?? X[f]) - X[f]) * u
    }

    Repeater {
        id: cartoes
        model: w.n + 1
        delegate: Item {
            id: c
            required property int index
            readonly property bool add: index === w.n
            readonly property real d: Math.abs(index - w.pos)
            readonly property real k: w.e3(w.cl((w.agora - w.t0 - d * 26 * w.sp) / (460 * w.sp), 0, 1))
            readonly property bool on: index === Math.round(w.to)
            width: w.bw; height: w.bh
            x: w.width / 2 + (w.xs[index] - w.centro) * (0.55 + 0.45 * k) - w.bw / 2
            y: w.height / 2 - w.bh / 2 - 10 + (1 - k) * 24
            z: 99 - Math.round(d * 2)
            // o escolhido some na hora: quem continua é o wallpaper crescendo a partir dele
            opacity: index === w.escolhido ? 0 : k * (1 - w.fora)
            scale: w.sc(index) * (0.86 + 0.14 * k) * (1 - w.fora * 0.06)
            visible: opacity > 0.01 && Math.abs(x + w.bw / 2 - w.width / 2) < w.width / 2 + w.bw

            RectangularShadow { anchors.fill: parent; radius: 12; blur: 34; offset.y: 10; color: "#73000000" }
            Item {
                id: foto
                anchors.fill: parent
                visible: false
                layer.enabled: true
                Image {
                    anchors.fill: parent
                    visible: !c.add
                    source: c.add ? "" : "file://" + encodeURI(w.walls[c.index].mini || w.walls[c.index].imagem)
                    sourceSize: Qt.size(w.bw * 2, w.bh * 2)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Rectangle { id: canto; anchors.fill: parent; radius: Tema.raio * 0.3 + 8; visible: false; layer.enabled: true }
            Arredondado { anchors.fill: parent; fonte: foto; mascara: canto; visible: !c.add }
            // "Adicionar foto": vidro com borda tracejada
            Item {
                visible: c.add
                anchors.fill: parent
                Rectangle { anchors.fill: parent; radius: canto.radius; color: Qt.rgba(1, 1, 1, 0.12) }
                Canvas {
                    anchors.fill: parent; anchors.margins: 8
                    property bool on: c.on
                    onOnChanged: requestPaint()
                    onPaint: {
                        const g = getContext("2d"); g.reset()
                        g.strokeStyle = on ? "white" : "rgba(255,255,255,0.5)"; g.lineWidth = 2
                        if (!on) g.setLineDash([6, 5])
                        g.beginPath(); g.roundedRect(1, 1, width - 2, height - 2, 6, 6); g.stroke()
                    }
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 10
                    Glifo { nome: "plus"; width: 38; height: 38; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { text: "Adicionar foto"; color: "white"; font.family: Tema.fonte; font.pixelSize: 15; anchors.horizontalCenter: parent.horizontalCenter }
                }
            }
            Rectangle { anchors.fill: parent; radius: canto.radius; color: "transparent"; border.width: c.on ? 2 : 1; border.color: c.on ? "white" : Qt.rgba(1, 1, 1, 0.14) }
        }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: w.height / 2 + 200 * Math.max(1, w.bh / 340)
        opacity: w.entrada * (1 - w.fora)
        spacing: 3
        readonly property int r: Math.round(w.to)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parent.r === w.n ? "Adicionar foto" : (w.walls[parent.r] ? w.walls[parent.r].nome : "")
            color: "white"; font.family: Tema.fonte; font.pixelSize: 17; font.weight: Font.Medium
            style: Text.Raised; styleColor: "#99000000"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parent.r === w.n ? "Escolha imagens do seu computador. Elas ficam em .local/share/wallpapers."
                : w.walls[parent.r] && w.walls[parent.r].meu ? "Setas, roda do mouse ou arraste. Enter aplica. Delete tira do carrossel."
                : "Setas, roda do mouse ou arraste. Enter ou clique aplica."
            color: "white"; opacity: 0.85; font.family: Tema.fonte; font.pixelSize: 13
            style: Text.Raised; styleColor: "#99000000"
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property real x0: 0
        property real to0: 0
        property bool mexeu: false
        onWheel: (e) => {
            w.acc += Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? -e.angleDelta.x : -e.angleDelta.y
            if (Math.abs(w.acc) >= 40) { w.ir(Math.round(w.to) + Math.sign(w.acc)); w.acc = 0 }
        }
        onPressed: (e) => { x0 = e.x; to0 = w.to; mexeu = false }
        onPositionChanged: (e) => {
            const d = e.x - x0
            if (Math.abs(d) > 6) mexeu = true
            if (mexeu) w.to = w.cl(to0 - d / (w.bw * 0.8), 0, w.n)
        }
        onReleased: (e) => {
            if (e.button === Qt.RightButton) { w.fechar(); return }
            if (mexeu) { w.ir(Math.round(w.to)); return }
            let melhor = -1, z = -1
            for (let i = 0; i <= w.n; i++) {
                const c = cartoes.itemAt(i)
                if (!c || !c.visible) continue
                const s = c.scale, cx = c.x + c.width / 2, cy = c.y + c.height / 2
                if (Math.abs(e.x - cx) <= c.width * s / 2 && Math.abs(e.y - cy) <= c.height * s / 2 && c.z > z) { melhor = i; z = c.z }
            }
            melhor >= 0 ? w.aplicar(melhor) : w.fechar()
        }
    }

    Keys.onPressed: (e) => {
        const r = Math.round(w.to)
        if (e.key === Qt.Key_Right || e.key === Qt.Key_Down) w.ir(r + 1)
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Up) w.ir(r - 1)
        else if (e.key === Qt.Key_Home) w.ir(0)
        else if (e.key === Qt.Key_End) w.ir(w.n)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) w.aplicar(r)
        else if (e.key === Qt.Key_Delete && r < w.n && w.walls[r].meu) { Estado.rodar(["gio", "trash", w.walls[r].imagem]); Estado.recarregarWalls() }
        else if (e.key === Qt.Key_Escape || e.key === Qt.Key_W) w.fechar()
        else return
        e.accepted = true
    }

    // "Adicionar foto": abre o seletor de arquivos do KDE e copia as fotos pro carrossel
    Process {
        id: escolher
        command: ["sh", "-c", 'f=$(kdialog --title "Fotos pro carrossel" --getopenfilename "$HOME" "image/jpeg image/png image/webp image/avif" --multiple --separate-output) && [ -n "$f" ] && printf "%s\\n" "$f" | while IFS= read -r a; do sug-carrossel adicionar "$a"; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const L = this.text.trim().split("\n").filter(x => x)
                Estado.recarregarWalls()
                if (L.length) Estado.aplicarWall(L[L.length - 1], undefined, 0.5, 0.5)
            }
        }
    }
}
