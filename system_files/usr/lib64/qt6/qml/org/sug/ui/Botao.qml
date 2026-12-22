// Botão do SUG: ícone (e texto opcional) com fundo que aparece ao passar o mouse.
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: b
    property string icone: ""
    property string texto: ""
    property bool destaque: false
    property real tamIcone: 20
    signal clicado()
    implicitWidth: texto ? linha.implicitWidth + 24 : 40
    implicitHeight: 40
    radius: 8
    color: destaque ? Kirigami.Theme.highlightColor : (area.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent")
    Behavior on color { ColorAnimation { duration: 150 } }
    scale: area.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Row {
        id: linha
        anchors.centerIn: parent
        spacing: 8
        Kirigami.Icon { source: b.icone; width: b.tamIcone; height: b.tamIcone; anchors.verticalCenter: parent.verticalCenter; color: b.destaque ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor }
        Text { visible: b.texto !== ""; text: b.texto; color: b.destaque ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: b.clicado() }
}
