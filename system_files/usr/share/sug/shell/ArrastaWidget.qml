// Deixa um widget ser arrastado pela área de trabalho (como no protótipo). Botão direito tira ele.
// A janela do widget já cobre a tela inteira (com máscara), então a posição do mouse é sempre a da tela.
import QtQuick

MouseArea {
    id: a
    property var janela                 // a janela do widget (nome, pos)
    property real largura: 1920
    property real altura: 1080
    property real larguraW: 300
    property real alturaW: 150
    property point pega                 // onde o widget foi pego (dentro dele)
    anchors.fill: parent
    z: -1
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor
    onPressed: (m) => { pega = Qt.point(m.x, m.y) }
    onPositionChanged: (m) => {
        if (!pressed || !janela || !(m.buttons & Qt.LeftButton)) return
        const p = mapToItem(null, m.x, m.y)
        janela.pos = Qt.point(Math.round(Math.max(0, Math.min(largura - larguraW, p.x - pega.x))),
                              Math.round(Math.max(0, Math.min(altura - alturaW, p.y - pega.y))))
    }
    onReleased: (m) => { if (janela && m.button === Qt.LeftButton) Estado.guardarPosWidget(janela.nome, janela.pos) }
    onClicked: (m) => {
        if (m.button !== Qt.RightButton || !janela) return
        const w = Object.assign({}, Estado.cfg.widgets); w[janela.nome] = false
        Estado.ajustar({ widgets: w })
    }
}
