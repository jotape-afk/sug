// Widget "Uso do PC": processador, placa de vídeo e memória em barras.
import QtQuick

Item {
    id: u
    width: 280; height: 150
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    readonly property var d: Estado.uso
    readonly property var linhas: [
        ["Processador", d.cpu, d.cpu === null || d.cpu === undefined ? "—" : Math.round(d.cpu) + "%"],
        ["Placa de vídeo", d.gpu, d.gpu === null || d.gpu === undefined ? "—" : Math.round(d.gpu) + "%"],
        ["Memória", d.ram && d.ramTotal ? d.ram / d.ramTotal * 100 : null, d.ram === null || d.ram === undefined ? "—" : d.ram.toFixed(1).replace(".", ",") + " GB"]
    ]
    Vidro { anchors.fill: parent; gx: u.gx; gy: u.gy; tw: u.tw; th: u.th }
    Column {
        anchors { fill: parent; margins: 16 }
        spacing: 13
        Text { text: "Uso do PC"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold }
        Repeater {
            model: u.linhas
            delegate: Row {
                required property var modelData
                width: parent.width
                spacing: 8
                Text { width: 104; text: modelData[0]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                Rectangle {
                    width: parent.width - 104 - 62 - 16; height: 7; radius: 4; anchors.verticalCenter: parent.verticalCenter
                    color: Tema.hov
                    Rectangle {
                        height: parent.height; radius: 4; color: Tema.acc
                        width: modelData[1] === null || modelData[1] === undefined ? 0 : parent.width * Math.max(0, Math.min(1, modelData[1] / 100))
                        Behavior on width { NumberAnimation { duration: 800; easing.type: Easing.OutCubic } }
                    }
                }
                Text { width: 62; horizontalAlignment: Text.AlignRight; text: modelData[2]; color: Tema.ink; font.family: Tema.mono; font.pixelSize: 13; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }
}
