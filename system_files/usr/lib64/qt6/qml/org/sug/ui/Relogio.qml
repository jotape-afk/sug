// Relógio grande sem fundo, com sombra (o widget de relógio do protótipo).
import QtQuick
import QtQuick.Effects

Item {
    id: r
    property date agora: new Date()
    implicitWidth: 320
    implicitHeight: 140
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: r.agora = new Date() }
    Column {
        id: col
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: false
        Text {
            anchors.right: parent.right
            text: Qt.formatTime(r.agora, "hh:mm")
            color: "white"
            font.pixelSize: Math.min(r.height * 0.62, 86)
            font.weight: Font.Light
            font.features: { "tnum": 1 }
        }
        Text {
            anchors.right: parent.right
            text: { const s = r.agora.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) }
            color: "white"
            font.pixelSize: 17
        }
    }
    MultiEffect { source: col; anchors.fill: col; shadowEnabled: true; shadowColor: "#99000000"; shadowBlur: 0.8; shadowVerticalOffset: 2 }
}
