import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"
    toolTipMainText: "Uso do PC"
    toolTipSubText: "Clique pra abrir o gerenciador de tarefas"

    Loader { id: sens; source: "Sensores.qml" }
    readonly property var s: sens.item
    function f(v, suf) { return (v === undefined || isNaN(v)) ? "—" : Math.round(v) + suf }

    P5Support.DataSource { id: exec; engine: "executable"; onNewData: (f) => disconnectSource(f) }

    fullRepresentation: MouseArea {
        Layout.minimumWidth: linha.implicitWidth + 12
        Layout.preferredWidth: linha.implicitWidth + 12
        hoverEnabled: true
        onClicked: exec.connectSource("sug tarefas")
        Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 8; color: parent.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent" }
        Row {
            id: linha
            anchors.centerIn: parent
            spacing: 14
            Repeater {
                model: [
                    ["CPU", raiz.f(raiz.s ? raiz.s.cpu : NaN, "%")],
                    ["GPU", raiz.f(raiz.s ? raiz.s.gpu : NaN, "%")],
                    ["RAM", raiz.s && !isNaN(raiz.s.ramUsada) ? raiz.s.ramUsada.toFixed(1).replace(".", ",") + " GB" : "—"],
                    ["", raiz.f(raiz.s ? raiz.s.temp : NaN, "°C")]
                ]
                delegate: Row {
                    visible: modelData[1] !== "—" || index < 3
                    spacing: 5
                    Text { visible: modelData[0] !== ""; text: modelData[0]; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13 }
                    Text { text: modelData[1]; color: Kirigami.Theme.textColor; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                }
            }
        }
    }
}
