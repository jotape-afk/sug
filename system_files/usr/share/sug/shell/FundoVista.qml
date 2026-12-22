// O wallpaper e as trocas do protótipo: círculo (saindo do clique), onda, deslizar, esmaecer
// e "cartão" (a foto do carrossel cresce até virar a tela inteira).
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: f
    property url fonte
    property string transicao: "circulo"
    property real origemX: 0.5
    property real origemY: 0.5
    property rect cartao: Qt.rect(0, 0, 0, 0)
    property real velocidade: 1
    property real p: 0
    clip: true

    Rectangle { anchors.fill: parent; color: "#0b1117" }

    readonly property size tam: Qt.size(Math.round(width), Math.round(height))
    readonly property real cx: origemX * width
    readonly property real cy: origemY * height
    readonly property real longe: Math.hypot(Math.max(cx, width - cx), Math.max(cy, height - cy))

    Image {
        id: base
        width: f.width; height: f.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: f.tam
        x: f.transicao === "deslizar" && anim.running ? -f.width * 0.04 * f.p : 0
    }

    Image {
        id: nova
        width: f.width; height: f.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: f.tam
        visible: false
        layer.enabled: true
        onStatusChanged: if (status === Image.Ready && f.esperando) { f.esperando = false; anim.restart() }
    }

    // a imagem nova, mostrada pela máscara de cada transição
    MultiEffect {
        id: efeito
        anchors.fill: parent
        visible: nova.status === Image.Ready && (anim.running || f.segurando)
        source: nova
        maskEnabled: true
        maskSource: mascara
        maskThresholdMin: 0.5
        maskSpreadAtMin: f.transicao === "circulo" ? 1.0 : 0.15
        opacity: f.transicao === "esmaecer" || f.transicao === "nenhuma" ? Math.min(1, f.p * 1.4) : 1
        // círculo: 1.05 → 1 (como no protótipo); esmaecer: 1.03 → 1; deslizar: 4% → 0
        scale: f.transicao === "circulo" ? 1.05 - 0.05 * f.ease2 : f.transicao === "esmaecer" ? 1.03 - 0.03 * f.p : 1
        x: f.transicao === "deslizar" ? f.width * 0.04 * (1 - f.p) : 0
    }
    // escala do círculo anda mais devagar que a máscara (1600 ms contra 1200 ms no protótipo)
    property real ease2: 0

    Item {
        id: mascara
        anchors.fill: parent
        layer.enabled: true
        visible: false

        // círculo com borda macia de 200 px
        Shape {
            id: circ
            anchors.fill: parent
            visible: f.transicao === "circulo"
            preferredRendererType: Shape.CurveRenderer
            readonly property real r: Math.max(1, f.p * (f.longe + 240))
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: f.cx; centerY: f.cy; focalX: f.cx; focalY: f.cy
                    centerRadius: circ.r
                    GradientStop { position: 0; color: "white" }
                    GradientStop { position: Math.max(0, 1 - 200 / circ.r); color: "white" }
                    GradientStop { position: 1; color: "transparent" }
                }
                startX: 0; startY: 0
                PathLine { x: f.width; y: 0 }
                PathLine { x: f.width; y: f.height }
                PathLine { x: 0; y: f.height }
                PathLine { x: 0; y: 0 }
            }
        }
        // onda: círculo com a borda ondulando (90 pontos, como no protótipo)
        Shape {
            id: onda
            anchors.fill: parent
            visible: f.transicao === "onda"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: "white"
                PathPolyline { path: onda.pontos }
            }
            readonly property var pontos: {
                const k = f.p, r = f.longe * 1.15 * k, P = []
                for (let a = 0; a <= 90; a++) {
                    const A = a / 90 * Math.PI * 2
                    const q = r * (1 + 0.05 * Math.sin(A * 6 + k * 6) + 0.025 * Math.sin(A * 11 - k * 9))
                    P.push(Qt.point(f.cx + Math.cos(A) * q, f.cy + Math.sin(A) * q))
                }
                return P
            }
        }
        // deslizar: entra pela direita
        Rectangle {
            visible: f.transicao === "deslizar"
            x: f.width * (1 - f.p); width: f.width + 2; height: f.height
            color: "white"
        }
        // esmaecer e sem animação: tudo
        Rectangle { anchors.fill: parent; visible: f.transicao === "esmaecer" || f.transicao === "nenhuma"; color: "white" }
        // cartão: o retângulo do carrossel crescendo até a tela toda
        Rectangle {
            visible: f.transicao === "cartao"
            readonly property real k: f.p
            x: f.cartao.x * (1 - k)
            y: f.cartao.y * (1 - k)
            width: f.cartao.width + (f.width - f.cartao.width) * k
            height: f.cartao.height + (f.height - f.cartao.height) * k
            radius: 12 * (1 - k)
            color: "white"
        }
    }

    property bool esperando: false
    property bool segurando: false

    readonly property int duracao: (transicao === "circulo" ? 1200 : transicao === "cartao" ? 900 : transicao === "nenhuma" ? 1 : 1000) * velocidade
    ParallelAnimation {
        id: anim
        NumberAnimation {
            target: f; property: "p"; from: 0; to: 1
            duration: f.duracao
            easing.type: Easing.BezierSpline
            easing.bezierCurve: f.transicao === "circulo" ? [0.5, 0, 0.22, 1, 1, 1]
                : f.transicao === "cartao" ? [0.7, 0, 0.18, 1, 1, 1]
                : f.transicao === "onda" ? [0.65, 0, 0.35, 1, 1, 1]   // aproxima o easeInOutCubic do protótipo
                : [0.65, 0, 0.25, 1, 1, 1]
        }
        NumberAnimation { target: f; property: "ease2"; from: 0; to: 1; duration: 1600 * f.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1, 0.36, 1, 1, 1] }
        onFinished: { f.segurando = true; base.source = nova.source }
    }
    Connections {
        target: base
        function onStatusChanged() { if (base.status === Image.Ready && f.segurando) { f.segurando = false; f.p = 0; nova.source = "" } }
    }

    function trocar() {
        if (!fonte || String(fonte) === "") return
        if (transicao === "nenhuma" || base.status !== Image.Ready && !base.source.toString()) { anim.stop(); segurando = false; p = 0; base.source = fonte; return }
        if (String(fonte) === String(base.source) && !anim.running) return
        if (anim.running) { anim.stop(); base.source = nova.source }
        segurando = false; p = 0; ease2 = 0
        esperando = true
        nova.source = fonte
        if (nova.status === Image.Ready) { esperando = false; anim.restart() }
    }
    onFonteChanged: trocar()
    Component.onCompleted: if (fonte && String(fonte) !== "") base.source = fonte
}
