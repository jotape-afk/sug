import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.sug.ui

PlasmoidItem {
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"
    fullRepresentation: Relogio {
        Layout.preferredWidth: 340
        Layout.preferredHeight: 140
        Layout.minimumWidth: 200
        Layout.minimumHeight: 90
    }
}
