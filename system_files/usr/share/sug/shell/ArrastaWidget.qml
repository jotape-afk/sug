// Deixa um widget ser arrastado pela área de trabalho (como no protótipo). Botão direito tira ele.
// Ao apertar, a janela do widget passa a cobrir a tela inteira (transparente) até soltar: assim a posição
// do mouse é sempre a da tela, e o widget não "pula" quando o mouse anda rápido.
import QtQuick

MouseArea {
    id: a
    property var janela                 // a janela do widget (nome, pos, arrastando, cheia)
    property real largura: 1920
    property real altura: 1080
    property real larguraW: 300
    property real alturaW: 150
    property point pega                 // onde o widget foi pego (dentro dele)
    anchors.fill: parent
    z: -1
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor
    onPressed: (m) => {
        if (m.button !== Qt.LeftButton || !janela) return
        pega = Qt.point(m.x, m.y)
        janela.arrastando = true
    }
    onPositionChanged: (m) => {
        // só mexe depois que a janela já cobre a tela; antes disso as coordenadas ainda são as da janela pequena
        if (!pressed || !janela || !janela.cheia) return
        const p = mapToItem(null, m.x, m.y)
        janela.pos = Qt.point(Math.round(Math.max(0, Math.min(largura - larguraW, p.x - pega.x))),
                              Math.round(Math.max(0, Math.min(altura - alturaW, p.y - pega.y))))
    }
    onReleased: (m) => {
        if (!janela || m.button !== Qt.LeftButton) return
        janela.arrastando = false
        Estado.guardarPosWidget(janela.nome, janela.pos)
    }
    onCanceled: if (janela) janela.arrastando = false
    onClicked: (m) => {
        if (m.button !== Qt.RightButton || !janela) return
        const w = Object.assign({}, Estado.cfg.widgets); w[janela.nome] = false
        Estado.ajustar({ widgets: w })
    }
}
