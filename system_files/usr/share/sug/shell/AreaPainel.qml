// Área de transferência do protótipo (Win+V): o que você copiou, pra usar de novo. Fixar mantém o item.
import QtQuick

Item {
    id: a
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    signal fechar()
    Vidro { anchors.fill: parent; raio: Tema.raio * 1.1; gx: a.gx; gy: a.gy; tw: a.tw; th: a.th }
    Column {
        id: col
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10
        Row {
            width: parent.width; height: 30
            Text { width: parent.width - limpar.width; text: "Área de transferência"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 15; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
            Botao { id: limpar; texto: "Limpar tudo"; implicitHeight: 30; onClicado: Estado.limparCopias() }
        }
        Flickable {
            id: lista
            width: parent.width
            height: parent.height - 30 - nota.height - col.spacing * 2
            contentHeight: itens.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: itens
                width: lista.width
                spacing: 6
                Text { visible: !Estado.copias.length; width: parent.width; topPadding: 30; horizontalAlignment: Text.AlignHCenter; text: "Copie algo com Ctrl+C e ele aparece aqui."; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; wrapMode: Text.WordWrap }
                Repeater {
                    model: Estado.copias
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: itens.width
                        height: Math.max(44, tx.implicitHeight + 20)
                        radius: Tema.raio * 0.6
                        color: ma.containsMouse ? Tema.hov : Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.06)
                        border.width: 1
                        border.color: modelData.pin ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.5) : "transparent"
                        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.usarCopia(modelData) }
                        Text {
                            id: tx
                            x: 12; y: 10
                            width: parent.width - 12 - 72
                            text: modelData.t.replace(/\s+/g, " ").slice(0, 400)
                            color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13
                            wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight
                        }
                        Row {
                            anchors.right: parent.right; anchors.rightMargin: 4; y: 6
                            Botao { glifo: "pin"; implicitWidth: 32; implicitHeight: 32; tamGlifo: 15; ligado: modelData.pin; onClicado: Estado.fixarCopia(index) }
                            Botao { glifo: "x"; implicitWidth: 32; implicitHeight: 32; tamGlifo: 15; onClicado: Estado.apagarCopia(index) }
                        }
                    }
                }
            }
        }
        Text { id: nota; width: parent.width; text: "Clique num item pra copiar de novo e cole com Ctrl+V."; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12; wrapMode: Text.WordWrap }
    }
}
