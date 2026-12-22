import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.sug.ui

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"
    Loader { id: sens; source: "Sensores.qml" }
    readonly property var s: sens.item
    fullRepresentation: Vidro {
        Layout.preferredWidth: 290
        Layout.preferredHeight: 156
        Layout.minimumWidth: 230
        Layout.minimumHeight: 140
        Uso {
            anchors.fill: parent
            cpu: raiz.s ? raiz.s.cpu : NaN
            gpu: raiz.s ? raiz.s.gpu : NaN
            ramUsada: raiz.s ? raiz.s.ramUsada : NaN
            ramTotal: raiz.s ? raiz.s.ramTotal : NaN
        }
    }
}
