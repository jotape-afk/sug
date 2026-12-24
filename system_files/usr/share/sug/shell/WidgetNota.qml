// Widget de nota do protótipo: um papelzinho amarelo, meio torto, pra um lembrete rápido.
// O texto fica em ~/.config/sug/nota.txt e é salvo sozinho.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: w
    Rectangle {
        id: papel
        anchors.fill: parent
        rotation: -1.2
        antialiasing: true
        color: "#ffe788"
        topLeftRadius: 6; topRightRadius: 6; bottomLeftRadius: 6; bottomRightRadius: 18
        // sombra
        Rectangle { z: -1; anchors.fill: parent; anchors.topMargin: 8; anchors.leftMargin: 2; anchors.rightMargin: -2; anchors.bottomMargin: -10; radius: 14; color: "black"; opacity: 0.18 }
        // faixa de cima: é por ela que arrasta
        Rectangle { x: 0; y: 0; width: parent.width; height: 20; topLeftRadius: 6; topRightRadius: 6; color: Qt.rgba(0, 0, 0, 0.05) }
        Flickable {
            id: rol
            x: 14; y: 22; width: parent.width - 28; height: parent.height - 34
            contentHeight: texto.implicitHeight
            clip: true
            TextEdit {
                id: texto
                width: rol.width
                wrapMode: TextEdit.Wrap
                color: "#3d2c00"
                selectionColor: "#c9a227"
                font.family: Tema.fonte; font.pixelSize: 16
                textFormat: TextEdit.PlainText
                selectByMouse: true
                onTextChanged: if (arq.pronto) salvarT.restart()
                onCursorRectangleChanged: {
                    if (cursorRectangle.y + cursorRectangle.height > rol.contentY + rol.height) rol.contentY = cursorRectangle.y + cursorRectangle.height - rol.height
                    else if (cursorRectangle.y < rol.contentY) rol.contentY = cursorRectangle.y
                }
                Text { visible: !texto.text && !texto.activeFocus; text: "Escreva um lembrete"; color: "#3d2c0099"; font: texto.font }
            }
        }
    }
    FileView {
        id: arq
        property bool pronto: false
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/sug/nota.txt"
        onLoaded: { texto.text = text(); pronto = true }
    }
    // arquivo ainda não existe: libera o salvamento mesmo assim
    Timer { running: true; interval: 1500; onTriggered: arq.pronto = true }
    Timer { id: salvarT; interval: 600; onTriggered: arq.setText(texto.text) }
}
