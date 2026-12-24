// Proteção de tela do protótipo: o wallpaper andando bem devagar, escurecido, e o relógio grande
// mudando de lugar a cada 20 segundos. Some ao mexer no mouse ou no teclado.
import QtQuick
import QtQuick.Effects
import Quickshell.Services.Mpris

Item {
    id: p
    property date agora: new Date()
    readonly property var player: { const L = Mpris.players.values; return L.find(x => x.isPlaying) || null }
    Timer { interval: 1000; running: p.visible; repeat: true; triggeredOnStart: true; onTriggered: p.agora = new Date() }
    Rectangle { anchors.fill: parent; color: "black" }
    Image {
        id: foto
        anchors.fill: parent
        source: Estado.wallUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(p.width, p.height)
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: parent
        source: foto
        brightness: -0.22
        // Ken Burns: aproxima e afasta devagar
        SequentialAnimation on scale {
            running: p.visible
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 1.08; duration: 46000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.08; to: 1.0; duration: 46000; easing.type: Easing.InOutSine }
        }
    }
    Column {
        id: caixa
        property real fx: 0.2
        property real fy: 0.3
        x: fx * p.width; y: fy * p.height
        Behavior on x { NumberAnimation { duration: 3000; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } }
        Behavior on y { NumberAnimation { duration: 3000; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } }
        spacing: 6
        Text { text: Qt.formatTime(p.agora, "hh:mm"); color: "white"; font.family: Tema.fonte; font.pixelSize: Math.min(132, Math.max(64, p.width * 0.11)); font.weight: Font.Light; font.features: { "tnum": 1 }; style: Text.Raised; styleColor: "#66000000" }
        Text { text: { const s = p.agora.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) } color: "white"; font.family: Tema.fonte; font.pixelSize: 20 }
        Text { visible: !!p.player; text: p.player ? (p.player.trackTitle + (p.player.trackArtist ? ", " + p.player.trackArtist : "")) : ""; color: "white"; opacity: 0.85; font.family: Tema.fonte; font.pixelSize: 15 }
    }
    Timer { interval: 20000; running: p.visible; repeat: true; onTriggered: { caixa.fx = 0.1 + Math.random() * 0.5; caixa.fy = 0.12 + Math.random() * 0.48 } }
    onVisibleChanged: if (visible) { caixa.fx = 0.1 + Math.random() * 0.5; caixa.fy = 0.12 + Math.random() * 0.48 }
}
