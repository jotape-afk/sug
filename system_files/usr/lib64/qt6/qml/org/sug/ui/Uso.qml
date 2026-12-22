// Widget "Uso do PC": processador, placa de vídeo e memória em barras.
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: u
    property real cpu: NaN
    property real gpu: NaN
    property real ramUsada: NaN    // em GB
    property real ramTotal: NaN    // em GB
    implicitWidth: 280
    implicitHeight: 150
    readonly property var linhas: [
        ["Processador", u.cpu, isNaN(u.cpu) ? "—" : Math.round(u.cpu) + "%"],
        ["Placa de vídeo", u.gpu, isNaN(u.gpu) ? "—" : Math.round(u.gpu) + "%"],
        ["Memória", u.ramUsada / u.ramTotal * 100, isNaN(u.ramUsada) ? "—" : u.ramUsada.toFixed(1).replace(".", ",") + " GB"]
    ]
    Column {
        anchors { fill: parent; margins: 16 }
        spacing: 12
        Text { text: "Uso do PC"; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13; font.weight: Font.DemiBold }
        Repeater {
            model: u.linhas
            Row {
                width: parent.width
                spacing: 8
                Text { width: 100; text: modelData[0]; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                Rectangle {
                    width: parent.width - 100 - 64 - 16; height: 7; radius: 4; anchors.verticalCenter: parent.verticalCenter
                    color: Qt.rgba(1, 1, 1, 0.15)
                    Rectangle {
                        height: parent.height; radius: 4; color: Kirigami.Theme.highlightColor
                        width: isNaN(modelData[1]) ? 0 : parent.width * Math.max(0, Math.min(1, modelData[1] / 100))
                        Behavior on width { NumberAnimation { duration: 800; easing.type: Easing.OutCubic } }
                    }
                }
                Text { width: 64; horizontalAlignment: Text.AlignRight; text: modelData[2]; color: Kirigami.Theme.textColor; font.pixelSize: 13; font.weight: Font.Medium; font.features: { "tnum": 1 }; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }
}
