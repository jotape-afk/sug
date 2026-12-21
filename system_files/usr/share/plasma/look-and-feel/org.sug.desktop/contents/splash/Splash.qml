// Tela de quando o SUG liga: o símbolo, o nome e um anel girando (igual ao protótipo).
import QtQuick

Rectangle {
    id: root
    color: "#0d141a"
    property int stage

    Column {
        anchors.centerIn: parent
        spacing: 22
        opacity: 0
        NumberAnimation on opacity { to: 1; duration: 600; easing.type: Easing.OutCubic }

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "images/logo.svg"
            width: 96; height: 96
            sourceSize.width: 192; sourceSize.height: 192
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "SUG"
            color: "#ffffff"
            font.pixelSize: 30; font.bold: true; font.letterSpacing: 3
        }
        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "images/anel.svg"
            width: 40; height: 40
            sourceSize.width: 80; sourceSize.height: 80
            RotationAnimator on rotation { from: 0; to: 360; duration: 1000; loops: Animation.Infinite }
        }
    }
}
