// Botão do protótipo: fundo aparece no mouse, encolhe um pouco ao clicar.
import QtQuick

Rectangle {
    id: b
    property string glifo: ""
    property string texto: ""
    property real tamGlifo: 18
    property bool ligado: false
    property bool destaque: false
    signal clicado()
    signal clicadoDireito()
    readonly property alias passando: area.containsMouse
    implicitWidth: texto ? linha.implicitWidth + 20 : 40
    implicitHeight: 40
    radius: Tema.raio * 0.55
    color: destaque ? Tema.acc : (area.containsMouse || ligado) ? Tema.hov : "transparent"
    Behavior on color { ColorAnimation { duration: 140 } }
    Row {
        id: linha
        anchors.centerIn: parent
        spacing: 8
        Glifo { nome: b.glifo; visible: b.glifo !== ""; width: b.tamGlifo; height: b.tamGlifo; anchors.verticalCenter: parent.verticalCenter; escuro: b.destaque && Tema.onacc.r < 0.5 }
        Text { visible: b.texto !== ""; text: b.texto; color: b.destaque ? Tema.onacc : Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
    }
    scale: area.pressed ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: 110 } }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => m.button === Qt.RightButton ? b.clicadoDireito() : b.clicado()
    }
}
