// Menu do botão direito na área de trabalho.
import QtQuick

Item {
    id: m
    width: 230
    height: col.implicitHeight + 12
    property real tw: 1920
    property real th: 1080
    signal novaPasta()
    signal colar()
    property bool temColar: false
    signal novoTexto()
    property var itens: [
        ["Nova pasta", "plus", () => m.novaPasta()],
        ["Novo texto", "ren", () => m.novoTexto()],
        ["Colar", "paste", () => m.colar(), m.temColar],
        ["Trocar wallpaper", "img", () => Estado.carrosselAberto = true],
        ["Próximo wallpaper", "fwd", () => Estado.passo(1, (m.x + 20) / m.tw, (m.y + 20) / m.th)],
        ["Mosaico", "tile", () => Estado.atalhoKwin("SUG Mosaico")],
        ["Abrir o terminal", "list", () => Estado.rodar(["konsole"])],
        ["Ajustes do SUG", "brush", () => { Estado.ajustesAba = "look"; Estado.ajustesAberto = true }],
        ["Configurações do KDE", "info", () => Estado.rodar(["systemsettings"])]
    ]
    Vidro { sempreImitar: true; anchors.fill: parent; raio: Tema.raio * 0.8; gx: m.x; gy: m.y; tw: m.tw; th: m.th; opacidade: Math.min(1, Tema.pa + 0.14) }
    Column {
        id: col
        x: 6; y: 6
        width: parent.width - 12
        Repeater {
            model: m.itens
            delegate: Rectangle {
                required property var modelData
                width: col.width; height: 34
                radius: Tema.raio * 0.45
                color: a.containsMouse ? Tema.hov : "transparent"
                Row {
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    opacity: modelData[3] === false ? 0.4 : 1
                    Glifo { nome: modelData[1]; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: modelData[0]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea { id: a; anchors.fill: parent; hoverEnabled: true; enabled: modelData[3] !== false; onClicked: { m.visible = false; modelData[2]() } }
            }
        }
    }
}
