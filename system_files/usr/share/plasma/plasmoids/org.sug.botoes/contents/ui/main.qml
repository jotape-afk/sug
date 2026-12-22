// Os botões que o protótipo tinha na barra: wallpapers (roda do mouse troca o wallpaper) e mosaico.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"

    P5Support.DataSource { id: exec; engine: "executable"; onNewData: (f) => disconnectSource(f) }
    function rodar(c) { exec.connectSource(c + " #" + Date.now()) }

    fullRepresentation: RowLayout {
        spacing: 4
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 22; color: Qt.rgba(1, 1, 1, 0.18); Layout.rightMargin: 4 }
        Botao {
            icone: "preferences-desktop-wallpaper"
            Layout.preferredHeight: 38
            onClicado: raiz.rodar("sug-carrossel")
            WheelHandler {
                property real acc: 0
                onWheel: (e) => { acc += e.angleDelta.y; if (Math.abs(acc) >= 120) { raiz.rodar("sug-carrossel " + (acc < 0 ? "proximo" : "anterior")); acc = 0 } }
            }
        }
        Botao {
            icone: "view-grid"
            Layout.preferredHeight: 38
            onClicado: raiz.rodar("gdbus call --session --dest org.kde.kglobalaccel --object-path /component/kwin --method org.kde.kglobalaccel.Component.invokeShortcut 'SUG Mosaico'")
        }
    }
}
