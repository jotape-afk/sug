// Botão do protótipo: fundo aparece no mouse, encolhe um pouco ao clicar.
import QtQuick

Rectangle {
    id: b
    property string glifo: ""
    property string texto: ""
    property real tamGlifo: 18
    property bool ligado: false
    property bool destaque: false
    property bool naBarra: false
    readonly property color tinta: destaque ? Tema.onacc : naBarra ? Tema.inkBarra : Tema.ink
    signal clicado()
    signal clicadoDireito()
    readonly property alias passando: area.containsMouse
    implicitWidth: texto ? linha.implicitWidth + 20 : 40
    implicitHeight: 40
    radius: Tema.raio * 0.55
    color: destaque ? Tema.acc : (area.containsMouse || ligado) ? (naBarra && Tema.y2k ? Qt.rgba(1, 1, 1, 0.22) : Tema.hov) : "transparent"
    Behavior on color { ColorAnimation { duration: 140 } }
    Rectangle {
        anchors.fill: parent; radius: parent.radius
        visible: b.destaque && Tema.y2k
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.6) }
            GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.1) }
            GradientStop { position: 0.51; color: Qt.rgba(0, 0, 0, 0.1) }
            GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.2) }
        }
    }
    Row {
        id: linha
        anchors.centerIn: parent
        spacing: 8
        Glifo { nome: b.glifo; visible: b.glifo !== ""; width: b.tamGlifo; height: b.tamGlifo; anchors.verticalCenter: parent.verticalCenter; cor: b.tinta }
        Text { visible: b.texto !== ""; text: b.texto; color: b.tinta; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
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
