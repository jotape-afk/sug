// Prévia ao passar o mouse num ícone da barra: o nome do app e as janelas abertas
// (clique pra ir pra janela, X pra fechar). O KWin não deixa a interface copiar a imagem das janelas,
// então a prévia mostra a lista com os títulos.
import QtQuick

Item {
    id: d
    property var grupo: null
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    readonly property var janelas: grupo ? grupo.janelas : []
    implicitWidth: Math.max(220, Math.min(340, col.implicitWidth + 24))
    implicitHeight: col.implicitHeight + 20
    Vidro { anchors.fill: parent; raio: Tema.raio * 0.9; gx: d.gx; gy: d.gy; tw: d.tw; th: d.th }
    HoverHandler {
        onHoveredChanged: { Estado.dicaComMouse = hovered; if (hovered) saiu.stop(); else saiu.restart() }
    }
    Timer { id: saiu; interval: 300; onTriggered: if (!Estado.dicaComMouse) Estado.esconderDica() }
    Column {
        id: col
        x: 12; y: 10
        width: d.width - 24
        spacing: 4
        Row {
            spacing: 8
            Image { source: d.grupo ? d.grupo.icone : ""; width: 20; height: 20; sourceSize: Qt.size(40, 40); anchors.verticalCenter: parent.verticalCenter }
            Text { text: d.grupo ? d.grupo.nome : ""; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
        }
        Text { visible: !d.janelas.length; text: "Clique pra abrir"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12; topPadding: 2 }
        Repeater {
            model: d.janelas
            delegate: Rectangle {
                required property var modelData
                width: col.width; height: 34
                radius: Tema.raio * 0.5
                color: lm.containsMouse ? Tema.hov : modelData.ativa && !modelData.min ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.16) : "transparent"
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 8 - 34
                    text: modelData.titulo || d.grupo.nome
                    color: modelData.min ? Tema.mut : Tema.ink
                    font.family: Tema.fonte; font.pixelSize: 13; elide: Text.ElideRight
                }
                MouseArea { id: lm; anchors.fill: parent; hoverEnabled: true; onClicked: { Estado.esconderDica(); Estado.janela("focar", modelData.id) } }
                Botao { x: parent.width - 32; anchors.verticalCenter: parent.verticalCenter; glifo: "x"; implicitWidth: 28; implicitHeight: 28; tamGlifo: 13; onClicado: Estado.janela("fechar", modelData.id) }
            }
        }
    }
}
