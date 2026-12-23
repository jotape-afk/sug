// Bloco de notas do SUG, igual ao do protótipo: abriu, escreveu, salvou sozinho em Documentos/Notas.
// Abre .txt também (pelo Dolphin ou pelo botão Abrir).
import QtQuick
import Quickshell.Io

Item {
    id: n
    property string caminho: ""
    property string estado: caminho ? "Salvo" : "Nova nota (salva sozinha quando você escrever)"
    readonly property string nomeArquivo: caminho ? caminho.split("/").pop() : "Nova nota"
    readonly property string titulo: nomeArquivo + " — Bloco de notas"
    property bool carregou: false
    signal fecharPedido()

    Rectangle { anchors.fill: parent; color: Tema.vidro(Tema.solido ? 1 : Estado.desfoqueReal ? Math.max(Tema.pa, 0.8) : 0.95) }

    FileView {
        id: arq
        path: n.caminho
        blockLoading: true
        printErrors: false
        onLoaded: if (!n.carregou) { texto.text = arq.text(); n.carregou = true; texto.cursorPosition = 0 }
    }
    Component.onCompleted: { if (caminho) { texto.text = arq.text(); carregou = true } else carregou = true; texto.forceActiveFocus() }

    Timer { id: salvar; interval: 600; onTriggered: n.gravar() }
    function gravar() {
        if (!caminho) {
            const d = new Date(), p = (x) => String(x).padStart(2, "0")
            caminho = Estado.pastaNotas + "/anotacao-" + d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate()) + "-" + p(d.getHours()) + p(d.getMinutes()) + p(d.getSeconds()) + ".txt"
        }
        arq.setText(texto.text)
        estado = "Salvo em " + caminho.replace(Estado.casa + "/", "")
    }

    // ---------- texto ----------
    Flickable {
        id: rolo
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: rodape.top; margins: 4 }
        contentWidth: width
        contentHeight: Math.max(height, texto.contentHeight + 24)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        function garantir(r) {
            if (contentY >= r.y) contentY = r.y
            else if (contentY + height <= r.y + r.height + 12) contentY = r.y + r.height + 12 - height
        }
        TextEdit {
            id: texto
            x: 14; y: 12
            width: rolo.width - 28
            color: Tema.ink
            selectionColor: Tema.acc
            selectedTextColor: Tema.onacc
            font.family: Tema.mono
            font.pixelSize: 14
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            persistentSelection: true
            onTextChanged: if (n.carregou) { n.estado = "Salvando..."; salvar.restart() }
            onCursorRectangleChanged: rolo.garantir(cursorRectangle)
            Keys.onPressed: (e) => {
                if (e.modifiers & Qt.ControlModifier) {
                    if (e.key === Qt.Key_S) { salvar.stop(); n.gravar(); e.accepted = true }
                    else if (e.key === Qt.Key_N) { Estado.abrirNota(""); e.accepted = true }
                    else if (e.key === Qt.Key_O) { Estado.escolherNota(); e.accepted = true }
                    else if (e.key === Qt.Key_W) { n.fecharPedido(); e.accepted = true }
                }
            }
            Text { visible: !texto.text; text: "Escreva aqui"; color: Tema.mut; font: texto.font }
        }
        MouseArea { anchors.fill: parent; z: -1; cursorShape: Qt.IBeamCursor; onPressed: (m) => { texto.forceActiveFocus(); texto.cursorPosition = texto.length } }
    }
    Rectangle {
        visible: rolo.contentHeight > rolo.height
        x: parent.width - 8; width: 4; radius: 2
        y: rolo.y + rolo.contentY / rolo.contentHeight * rolo.height
        height: Math.max(30, rolo.height / rolo.contentHeight * rolo.height)
        color: Tema.sel
    }

    // ---------- rodapé ----------
    Item {
        id: rodape
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 44
        Rectangle { width: parent.width; height: 1; color: Tema.linha }
        Text {
            anchors { left: parent.left; leftMargin: 14; right: botoes.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
            text: n.estado + (texto.length ? "  ·  " + texto.length + " caracteres" : "")
            color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12; elide: Text.ElideMiddle
        }
        Row {
            id: botoes
            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
            Botao { glifo: "plus"; texto: "Nova"; implicitHeight: 32; onClicado: Estado.abrirNota("") }
            Botao { glifo: "open"; texto: "Abrir"; implicitHeight: 32; onClicado: Estado.escolherNota() }
            Botao { glifo: "list"; texto: "Pasta"; implicitHeight: 32; onClicado: Estado.rodar(["xdg-open", n.caminho ? n.caminho.substring(0, n.caminho.lastIndexOf("/")) : Estado.pastaNotas]) }
        }
    }
}
