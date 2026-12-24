// Menu do botão direito num ícone da barra: abrir outra janela, fixar/desafixar, fechar.
import QtQuick

Item {
    id: m
    property var grupo: null
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    signal fechar()
    readonly property bool fixo: !!grupo && !!grupo.app && Estado.barraFixos.some(a => a.id === grupo.app.id)
    readonly property var itens: {
        const L = []
        if (!grupo) return L
        if (grupo.app) L.push([grupo.janelas.length ? "Abrir outra janela" : "Abrir", "plus", () => Estado.abrirApp(grupo.app)])
        if (grupo.app) L.push([fixo ? "Desafixar da barra" : "Fixar na barra", "pin", () => fixo ? Estado.desafixar(grupo.app.id) : Estado.fixar(grupo.app.id)])
        if (grupo.janelas.length === 1) L.push(["Minimizar", "min", () => Estado.janela("minimizar", grupo.janelas[0].id)])
        if (grupo.janelas.length) L.push([grupo.janelas.length > 1 ? "Fechar todas as janelas" : "Fechar janela", "x", () => grupo.janelas.forEach(j => Estado.janela("fechar", j.id))])
        return L
    }
    implicitWidth: 240
    implicitHeight: col.implicitHeight + 12
    Vidro { anchors.fill: parent; raio: Tema.raio * 0.8; gx: m.gx; gy: m.gy; tw: m.tw; th: m.th; opacidade: Math.min(1, Tema.pa + 0.14) }
    Column {
        id: col
        x: 6; y: 6
        width: parent.width - 12
        Text { text: m.grupo ? m.grupo.nome : ""; width: parent.width; leftPadding: 10; topPadding: 4; bottomPadding: 6; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight }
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
                    Glifo { nome: modelData[1]; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: modelData[0]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea { id: a; anchors.fill: parent; hoverEnabled: true; onClicked: { m.fechar(); modelData[2]() } }
            }
        }
    }
}
