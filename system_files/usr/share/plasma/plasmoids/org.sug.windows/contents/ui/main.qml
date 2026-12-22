// O botão "Windows" da bandeja do protótipo: reinicia o PC direto no Windows (pergunta antes).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.sug.ui

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"
    toolTipMainText: "Reiniciar no Windows"
    toolTipSubText: "O PC reinicia e já abre o Windows. Quando reiniciar por lá, volta pro SUG."
    P5Support.DataSource { id: exec; engine: "executable"; onNewData: (f) => disconnectSource(f) }
    fullRepresentation: Item {
        Layout.minimumWidth: b.implicitWidth + 6
        Layout.preferredWidth: b.implicitWidth + 6
        Botao {
            id: b
            anchors.centerIn: parent
            icone: "sug-windows"
            texto: "Windows"
            tamIcone: 16
            height: 32
            radius: 16
            color: hov.hovered ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.07)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            onClicado: exec.connectSource("sug-windows #" + Date.now())
            HoverHandler { id: hov }
        }
    }
}
