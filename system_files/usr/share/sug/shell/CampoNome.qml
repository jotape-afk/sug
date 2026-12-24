// Campo pra renomear um arquivo no lugar do nome (já vem com o nome selecionado, sem a extensão).
import QtQuick

Rectangle {
    id: c
    property string nome: ""
    property bool ehPasta: false
    property bool alinharCentro: true
    signal pronto(string texto)
    signal cancelou()
    height: 22
    radius: 4
    color: Tema.pnl
    border.width: 1; border.color: Tema.acc
    TextInput {
        id: t
        anchors.fill: parent; anchors.margins: 3
        color: Tema.ink
        font.family: Tema.fonte; font.pixelSize: 13
        horizontalAlignment: c.alinharCentro ? TextInput.AlignHCenter : TextInput.AlignLeft
        clip: true
        selectByMouse: true
        selectionColor: Tema.acc; selectedTextColor: Tema.onacc
        property bool ativo: false
        Keys.onReturnPressed: { ativo = false; c.pronto(text) }
        Keys.onEnterPressed: { ativo = false; c.pronto(text) }
        Keys.onEscapePressed: { ativo = false; c.cancelou() }
        onActiveFocusChanged: if (!activeFocus && ativo) { ativo = false; c.pronto(text) }
    }
    onVisibleChanged: if (visible) {
        t.text = nome
        const p = nome.lastIndexOf(".")
        t.forceActiveFocus(); t.select(0, !ehPasta && p > 0 ? p : nome.length); t.ativo = true
    } else t.ativo = false
}
