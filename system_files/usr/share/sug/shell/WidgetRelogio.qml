// Widget de relógio do protótipo: grande, sem fundo, com sombra.
import QtQuick
import QtQuick.Effects

Item {
    id: r
    property date agora: new Date()
    width: 300; height: 132
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: r.agora = new Date() }
    Column {
        id: col
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: false
        Text { anchors.right: parent.right; text: Qt.formatTime(r.agora, "hh:mm"); color: "white"; font.family: Tema.fonte; font.pixelSize: 76; font.weight: Font.Light; font.features: { "tnum": 1 } }
        Text {
            anchors.right: parent.right
            text: { const s = r.agora.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) }
            color: "white"; font.family: Tema.fonte; font.pixelSize: 17
        }
    }
    MultiEffect { source: col; anchors.fill: col; shadowEnabled: true; shadowColor: "#b3000000"; shadowBlur: 0.7; shadowVerticalOffset: 1 }
}
