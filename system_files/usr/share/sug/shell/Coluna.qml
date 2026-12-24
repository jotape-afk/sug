// Título de coluna clicável (ordena a lista), alinhado à esquerda como as linhas.
import QtQuick

Rectangle {
    id: c
    property string texto
    property bool ativa: false
    property string seta: "↓"
    signal clicado()
    implicitHeight: 30
    radius: Tema.raio * 0.45
    color: a.containsMouse ? Tema.hov : "transparent"
    Text {
        x: 10; anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 14
        text: c.texto + (c.ativa ? " " + c.seta : "")
        color: c.ativa ? Tema.ink : Tema.mut
        font.family: Tema.fonte; font.pixelSize: 13; font.weight: c.ativa ? Font.DemiBold : Font.Normal
        elide: Text.ElideRight
    }
    MouseArea { id: a; anchors.fill: parent; hoverEnabled: true; onClicked: c.clicado() }
}
