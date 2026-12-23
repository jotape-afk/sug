// Deixa um widget ser arrastado pela área de trabalho (como no protótipo). Botão direito tira ele.
// Fica por baixo do conteúdo, então os botões do widget continuam funcionando.
import QtQuick

MouseArea {
    id: a
    property var janela                // a janela do widget (tem nome, pos, implicitWidth/Height)
    property real largura: 1920
    property real altura: 1080
    property point inicio
    anchors.fill: parent
    z: -1
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor
    onPressed: (m) => { inicio = Qt.point(m.x, m.y) }
    onPositionChanged: (m) => {
        if (!pressed || !janela) return
        const x = Math.max(0, Math.min(largura - janela.implicitWidth, janela.pos.x + m.x - inicio.x))
        const y = Math.max(0, Math.min(altura - janela.implicitHeight, janela.pos.y + m.y - inicio.y))
        janela.pos = Qt.point(Math.round(x), Math.round(y))
    }
    onReleased: (m) => { if (janela && m.button === Qt.LeftButton) Estado.guardarPosWidget(janela.nome, janela.pos) }
    onClicked: (m) => {
        if (m.button !== Qt.RightButton || !janela) return
        const w = Object.assign({}, Estado.cfg.widgets); w[janela.nome] = false
        Estado.ajustar({ widgets: w })
    }
}
