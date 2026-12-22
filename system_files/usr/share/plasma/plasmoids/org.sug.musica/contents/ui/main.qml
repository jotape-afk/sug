import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.sug.ui

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"
    Loader { id: fonte; source: "Fonte.qml" }
    readonly property var f: fonte.item
    fullRepresentation: Vidro {
        Layout.preferredWidth: 360
        Layout.preferredHeight: 196
        Layout.minimumWidth: 260
        Layout.minimumHeight: 150
        Musica {
            anchors.fill: parent
            temPlayer: raiz.f ? raiz.f.temPlayer : false
            tocando: raiz.f ? raiz.f.tocando : false
            titulo: raiz.f ? raiz.f.titulo : ""
            artista: raiz.f ? raiz.f.artista : ""
            capa: raiz.f ? raiz.f.capa : ""
            onAnterior: if (raiz.f) raiz.f.anterior()
            onAlternar: if (raiz.f) raiz.f.alternar()
            onProxima: if (raiz.f) raiz.f.proxima()
        }
    }
}
