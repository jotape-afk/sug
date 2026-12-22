// Carrossel de wallpapers do SUG (Win+W). Igual ao do protótipo: cartões grandes no centro,
// encolhendo pras pontas, tudo andando com suavização. Enter ou clique aplica.
// Quem abre é o /usr/bin/sug-carrossel, que passa a lista e aplica o escolhido.
import QtQuick
import QtQuick.Window
import QtQuick.Effects
import QtQuick.Dialogs

Window {
    id: w
    visible: true
    width: Screen.width
    height: Screen.height
    visibility: Window.FullScreen
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    color: "transparent"
    title: "Wallpapers do SUG"

    // lista vinda do sug-carrossel: {walls:[{nome, imagem, mini, meu}], atual: n}
    property var walls: []
    property int n: walls.length
    property real to: 0
    property real pos: 0
    property real t0: 0
    property real agora: 0
    property real saindo: 0       // instante em que começou a fechar
    property real entrada: 0      // 0..1
    property real fora: 0         // 0..1
    property real acc: 0
    readonly property real bw: Math.min(190, width * 0.2)
    readonly property real bh: Math.min(430, height * 0.46)
    readonly property real gp: 9
    property int escolhido: -1

    function arquivoLista() {
        const a = Qt.application.arguments
        for (let i = a.length - 1; i >= 0; i--) if (String(a[i]).endsWith(".json")) return String(a[i])
        return ""
    }
    function carregar() {
        const x = new XMLHttpRequest()
        x.open("GET", "file://" + arquivoLista(), false)
        try { x.send() } catch (e) { console.log("SUG|ERRO|" + e); return }
        try {
            const d = JSON.parse(x.responseText)
            walls = d.walls || []
            to = pos = Math.max(0, Math.min(d.atual || 0, walls.length))
        } catch (e) { console.log("SUG|ERRO|lista inválida") }
    }
    function cl(v, a, b) { return Math.max(a, Math.min(b, v)) }
    function ir(i) { to = cl(i, 0, n) }
    function sc(i) { return Math.max(0.34, 1 - Math.abs(i - pos) * 0.115) }
    function e3(t) { return 1 - Math.pow(1 - t, 3) }
    function fechar() { if (!saindo) saindo = agora }
    function aplicar(i) {
        if (i === n) { seletor.open(); return }
        const c = cartoes.itemAt(i)
        const p = c.mapToItem(null, c.width / 2, c.height / 2)
        console.log("SUG|ESCOLHA|" + walls[i].imagem + "|" + (p.x / w.width).toFixed(3) + "|" + (p.y / w.height).toFixed(3))
        escolhido = i
        fechar()
    }

    Component.onCompleted: { carregar(); t0 = Date.now(); agora = t0; requestActivate(); raiz.forceActiveFocus() }

    // relógio da animação: tudo é recalculado a cada quadro, como no protótipo
    FrameAnimation {
        running: true
        onTriggered: {
            const dt = Math.min(0.064, frameTime)
            w.agora = Date.now()
            w.pos += (w.to - w.pos) * (1 - Math.exp(-dt * 1000 / 120))
            if (Math.abs(w.to - w.pos) < 0.0008) w.pos = w.to
            w.entrada = Math.min(1, (w.agora - w.t0) / 300)
            w.fora = w.saindo ? w.e3(Math.min(1, (w.agora - w.saindo) / 260)) : 0
            if (w.saindo && w.fora >= 1) Qt.quit()
        }
    }

    Item {
        id: raiz
        anchors.fill: parent
        focus: true

        Rectangle { anchors.fill: parent; color: "black"; opacity: 0.5 * w.entrada * (1 - w.fora) }

        // posição x (centro) de cada cartão, com os tamanhos que eles têm agora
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
                readonly property bool add: index === w.n
                readonly property real d: Math.abs(index - w.pos)
                readonly property real k: w.e3(w.cl((w.agora - w.t0 - d * 26) / 460, 0, 1))
                readonly property real v: k * (1 - w.fora)
                readonly property bool on: index === Math.round(w.to)
                width: w.bw; height: w.bh
                x: w.width / 2 + (raiz.xs[index] - raiz.centro) * (0.55 + 0.45 * k) - w.bw / 2
                y: w.height / 2 - w.bh / 2 - 10 + (1 - k) * 24
                z: 99 - Math.round(d * 2)
                opacity: index === w.escolhido ? Math.min(1, k) : v
                scale: w.sc(index) * (0.86 + 0.14 * k) * (index === w.escolhido ? 1 + 0.25 * w.fora : 1 - w.fora * 0.06)
                visible: Math.abs(x + w.bw / 2 - w.width / 2) < w.width / 2 + w.bw

                // sombra
                RectangularShadow { anchors.fill: parent; radius: 12; blur: 34; offset.y: 10; color: "#73000000" }
                // foto com cantos arredondados
                Item {
                    id: foto
                    anchors.fill: parent
                    visible: false
                    layer.enabled: true
                    Image {
                        anchors.fill: parent
                        visible: !c.add
                        source: c.add ? "" : (w.walls[index].mini || w.walls[index].imagem)
                        sourceSize: Qt.size(w.bw * 2, w.bh * 2)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
                Rectangle { id: canto; anchors.fill: parent; radius: 12; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: parent; source: foto; maskEnabled: true; maskSource: canto; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                // cartão "Adicionar foto"
                Rectangle {
                    visible: c.add
                    anchors.fill: parent
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.12)
                    Rectangle { anchors.fill: parent; anchors.margins: 8; radius: 8; color: "transparent"; border.width: 2; border.color: c.on ? "white" : Qt.rgba(1, 1, 1, 0.5) }
                    Column {
                        anchors.centerIn: parent
                        spacing: 10
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "+"; color: "white"; font.pixelSize: 46; font.weight: Font.Light }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Adicionar foto"; color: "white"; font.pixelSize: 15 }
                    }
                }
                // contorno
                Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border.width: c.on ? 2 : 1; border.color: c.on ? "white" : Qt.rgba(1, 1, 1, 0.14) }
            }
        }

        // nome embaixo
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: w.height / 2 + w.bh / 2 + 34
            opacity: w.entrada * (1 - w.fora)
            spacing: 4
            readonly property int r: Math.round(w.to)
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: parent.r === w.n ? "Adicionar foto" : (w.walls[parent.r] ? w.walls[parent.r].nome : "")
                color: "white"; font.pixelSize: 19; font.weight: Font.Medium
                style: Text.Raised; styleColor: "#80000000"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: parent.r === w.n ? "Escolha imagens do seu computador. Elas ficam em Imagens › Wallpapers do SUG."
                    : (w.walls[parent.r] && w.walls[parent.r].meu ? "Setas, roda do mouse ou arraste. Enter aplica. Delete tira do carrossel."
                    : "Setas, roda do mouse ou arraste. Enter ou clique aplica. Esc fecha.")
                color: "white"; opacity: 0.85; font.pixelSize: 14
                style: Text.Raised; styleColor: "#80000000"
            }
        }

        // mouse: roda, arrastar, clicar
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            property real x0: 0
            property real to0: 0
            property bool mexeu: false
            onWheel: (e) => {
                w.acc += Math.abs(e.angleDelta.x) > Math.abs(e.angleDelta.y) ? -e.angleDelta.x : -e.angleDelta.y
                if (Math.abs(w.acc) >= 60) { w.ir(Math.round(w.to) + Math.sign(w.acc)); w.acc = 0 }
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
                for (let i = 0; i <= w.n; i++) {
                    const c = cartoes.itemAt(i)
                    const p = c.mapFromItem(raiz, e.x, e.y)
                    // conta com a escala do cartão
                    const s = c.scale, cx = c.width / 2, cy = c.height / 2
                    if (Math.abs(p.x - cx) <= cx * s && Math.abs(p.y - cy) <= cy * s && c.visible) {
                        if (i === Math.round(w.to)) w.aplicar(i); else w.ir(i)
                        return
                    }
                }
                w.fechar()
            }
        }

        Keys.onPressed: (e) => {
            const r = Math.round(w.to)
            if (e.key === Qt.Key_Right || e.key === Qt.Key_Down) w.ir(r + 1)
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Up) w.ir(r - 1)
            else if (e.key === Qt.Key_Home) w.ir(0)
            else if (e.key === Qt.Key_End) w.ir(w.n)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) w.aplicar(r)
            else if (e.key === Qt.Key_Delete && r < w.n && w.walls[r].meu) { console.log("SUG|REMOVER|" + w.walls[r].imagem); w.escolhido = -2; w.fechar() }
            else if (e.key === Qt.Key_Escape || e.key === Qt.Key_W) w.fechar()
            else return
            e.accepted = true
        }
    }

    FileDialog {
        id: seletor
        title: "Escolha fotos pro carrossel"
        fileMode: FileDialog.OpenFiles
        nameFilters: ["Imagens (*.jpg *.jpeg *.png *.webp *.avif *.jxl)"]
        onAccepted: { console.log("SUG|ADICIONAR|" + selectedFiles.map(u => decodeURIComponent(String(u).replace("file://", ""))).join("\t")); w.fechar() }
    }

    // perdeu o foco (clicou em outra coisa): fecha
    onActiveChanged: if (!active && !seletor.visible && agora - t0 > 600) fechar()
}
