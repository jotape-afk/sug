// Ícones da bandeja (Discord, Steam, Bluetooth...). Clique = abrir, botão direito = menu do app.
import QtQuick
import Quickshell.Services.SystemTray

Row {
    id: r
    property var janela: null
    spacing: 0
    Repeater {
        model: SystemTray.items
        delegate: Rectangle {
            required property var modelData
            width: 32; height: 40
            radius: Tema.raio * 0.55
            color: m.containsMouse ? (Tema.y2k ? Qt.rgba(1, 1, 1, 0.22) : Tema.hov) : "transparent"
            Image {
                anchors.centerIn: parent
                width: 18; height: 18
                source: modelData.icon
                sourceSize: Qt.size(36, 36)
                smooth: true
            }
            MouseArea {
                id: m
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: (e) => {
                    if (e.button === Qt.MiddleButton) { modelData.secondaryActivate(); return }
                    if (e.button === Qt.RightButton || modelData.onlyMenu) {
                        if (modelData.hasMenu && r.janela) {
                            const p = mapToItem(null, 0, 0)
                            modelData.display(r.janela, Math.round(p.x), Math.round(p.y))
                        }
                        return
                    }
                    modelData.activate()
                }
                onWheel: (w) => modelData.scroll(w.angleDelta.y, false)
            }
        }
    }
}
