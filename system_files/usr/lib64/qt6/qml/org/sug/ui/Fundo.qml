// Wallpaper com as trocas do protótipo: círculo saindo de onde você clicou, onda, deslizar e esmaecer.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: f
    property url fonte
    property string transicao: "circulo"   // circulo | onda | deslizar | esmaecer | nenhuma
    property real origemX: 0.5             // 0..1, de onde o círculo nasce
    property real origemY: 0.5
    property int duracao: 950
    property int preenchimento: Image.PreserveAspectCrop
    property color corDeFundo: "#0b1117"
    readonly property Image imagemAtual: base
    property real p: 0
    clip: true

    Rectangle { anchors.fill: parent; color: f.corDeFundo }

    readonly property size tam: Qt.size(Math.round(width * Screen.devicePixelRatio), Math.round(height * Screen.devicePixelRatio))

    Image {
        id: base
        width: f.width; height: f.height
        fillMode: f.preenchimento
        asynchronous: true
        sourceSize: f.tam
        x: f.transicao === "deslizar" && nova.status === Image.Ready ? -f.width * 0.25 * f.p : 0
        scale: f.transicao === "circulo" ? 1 + 0.03 * f.p : 1
    }

    Image {
        id: nova
        width: f.width; height: f.height
        fillMode: f.preenchimento
        asynchronous: true
        sourceSize: f.tam
        visible: false
        layer.enabled: usaMascara
        readonly property bool usaMascara: f.transicao === "circulo" || f.transicao === "onda"
        onStatusChanged: if (status === Image.Ready && f.esperando) { f.esperando = false; anim.restart() }
    }

    // o que aparece da imagem nova durante a troca
    Item {
        id: palco
        anchors.fill: parent
        visible: nova.status === Image.Ready && (anim.running || f.segurando)
        // deslizar / esmaecer: a própria imagem, mexida
        ShaderEffectSource {
            visible: !nova.usaMascara
            width: f.width; height: f.height
            sourceItem: nova
            hideSource: false
            live: false
            x: f.transicao === "deslizar" ? f.width * (1 - f.p) : 0
            opacity: f.transicao === "esmaecer" || f.transicao === "nenhuma" ? f.p : 1
        }
        // círculo / onda: máscara macia
        MultiEffect {
            visible: nova.usaMascara
            anchors.fill: parent
            source: nova
            maskEnabled: true
            maskSource: mascara
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
            scale: 1.06 - 0.06 * f.p
        }
    }

    Item {
        id: mascara
        anchors.fill: parent
        layer.enabled: true
        visible: false
        readonly property real cx: f.origemX * f.width
        readonly property real cy: f.origemY * f.height
        readonly property real maxR: Math.hypot(Math.max(cx, f.width - cx), Math.max(cy, f.height - cy)) + borda
        readonly property real borda: Math.max(90, f.width * 0.08)
        readonly property real r: Math.max(1, f.p * maxR)
        Shape {
            anchors.fill: parent
            visible: f.transicao === "circulo"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: mascara.cx; centerY: mascara.cy; centerRadius: mascara.r
                    focalX: mascara.cx; focalY: mascara.cy
                    GradientStop { position: 0; color: "white" }
                    GradientStop { position: Math.max(0, 1 - mascara.borda / mascara.r); color: "white" }
                    GradientStop { position: 1; color: "transparent" }
                }
                startX: 0; startY: 0
                PathLine { x: f.width; y: 0 }
                PathLine { x: f.width; y: f.height }
                PathLine { x: 0; y: f.height }
                PathLine { x: 0; y: 0 }
            }
        }
        // onda: uma faixa macia e levemente curva que varre a tela a partir do lado do clique
        Shape {
            id: onda
            anchors.fill: parent
            visible: f.transicao === "onda"
            readonly property bool daEsquerda: f.origemX < 0.5
            readonly property real frente: (f.width + mascara.borda * 2) * f.p - mascara.borda
            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: onda.daEsquerda ? onda.frente : f.width - onda.frente; y1: 0
                    x2: onda.daEsquerda ? onda.frente - mascara.borda * 1.6 : f.width - onda.frente + mascara.borda * 1.6; y2: f.height * 0.18
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: "white" }
                }
                startX: 0; startY: 0
                PathLine { x: f.width; y: 0 }
                PathLine { x: f.width; y: f.height }
                PathLine { x: 0; y: f.height }
                PathLine { x: 0; y: 0 }
            }
        }
    }

    property bool esperando: false
    property bool segurando: false
    property bool primeira: true

    NumberAnimation {
        id: anim
        target: f; property: "p"; from: 0; to: 1
        duration: f.transicao === "nenhuma" ? 1 : f.duracao
        easing.type: f.transicao === "deslizar" ? Easing.OutQuint : Easing.InOutCubic
        onFinished: { f.segurando = true; base.source = nova.source }
    }
    Connections {
        target: base
        function onStatusChanged() {
            if (base.status === Image.Ready && f.segurando) { f.segurando = false; f.p = 0; nova.source = "" }
        }
    }

    onFonteChanged: {
        if (!fonte || String(fonte) === "") return
        if (primeira || base.status !== Image.Ready) { primeira = false; base.source = fonte; return }
        if (String(fonte) === String(base.source) && !anim.running) return
        anim.stop(); segurando = false; p = 0
        esperando = true
        nova.source = fonte
        if (nova.status === Image.Ready) { esperando = false; anim.restart() }
    }
    Component.onCompleted: if (fonte && String(fonte) !== "") { primeira = false; base.source = fonte }
}
