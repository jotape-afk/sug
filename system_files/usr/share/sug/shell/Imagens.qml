// Visualizador de imagens do SUG, igual ao do protótipo: a foto grande, setas pra passar as outras da
// mesma pasta e "Usar como wallpaper" no meio. Roda do mouse dá zoom, arrastar move, duplo clique ajusta.
import QtQuick
import Qt.labs.folderlistmodel

Item {
    id: v
    property string arquivo: ""
    readonly property string pasta: arquivo ? arquivo.slice(0, arquivo.lastIndexOf("/")) : ""
    readonly property string nome: arquivo ? arquivo.split("/").pop() : "Imagens"
    readonly property string titulo: nome + " — Imagens"
    property real zoom: 1                       // 1 = cabe na janela
    signal fecharPedido()
    focus: true

    FolderListModel {
        id: fotos
        folder: v.pasta ? "file://" + v.pasta : ""
        showDirs: false
        caseSensitive: false
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.bmp", "*.avif", "*.svg"]
        sortCaseSensitive: false
    }
    function indice() { for (let k = 0; k < fotos.count; k++) if (fotos.get(k, "filePath") === arquivo) return k; return -1 }
    function passar(d) {
        if (fotos.count < 2) return
        const i = indice()
        arquivo = fotos.get(((i < 0 ? 0 : i) + d + fotos.count) % fotos.count, "filePath")
        zoom = 1; centralizar()
        troca.restart()
    }

    Rectangle { anchors.fill: parent; color: Qt.rgba(0.02, 0.03, 0.04, Tema.solido ? 1 : Estado.desfoqueReal ? 0.86 : 0.97) }

    // a foto
    Item {
        id: palco
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: barra.top; margins: 10 }
        clip: true
        Image {
            id: img
            width: palco.width * v.zoom; height: palco.height * v.zoom
            x: (palco.width - width) / 2; y: (palco.height - height) / 2
            source: v.arquivo ? "file://" + encodeURI(v.arquivo) : ""
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true; mipmap: true
            sourceSize: Qt.size(Math.min(4096, palco.width * 2.5), Math.min(4096, palco.height * 2.5))
            NumberAnimation on opacity { id: troca; from: 0.2; to: 1; duration: 220 }
        }
        Text { anchors.centerIn: parent; visible: img.status === Image.Error || !v.arquivo; text: v.arquivo ? "Não deu pra abrir essa imagem." : "Nenhuma imagem aberta."; color: "white"; opacity: 0.7; font.family: Tema.fonte; font.pixelSize: 14 }
        MouseArea {
            anchors.fill: parent
            property point ini
            property point base
            cursorShape: v.zoom > 1 ? (pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor) : Qt.ArrowCursor
            onPressed: (m) => { ini = Qt.point(m.x, m.y); base = Qt.point(img.x, img.y); v.forceActiveFocus() }
            onPositionChanged: (m) => { if (pressed && v.zoom > 1) { img.x = base.x + m.x - ini.x; img.y = base.y + m.y - ini.y } }
            onDoubleClicked: { v.zoom = v.zoom > 1 ? 1 : 2; img.x = (palco.width - img.width) / 2; img.y = (palco.height - img.height) / 2 }
            onWheel: (w) => {
                const z = Math.max(1, Math.min(8, v.zoom * (w.angleDelta.y > 0 ? 1.15 : 1 / 1.15)))
                // zoom em volta do mouse
                const fx = (w.x - img.x) / img.width, fy = (w.y - img.y) / img.height
                v.zoom = z
                img.x = z === 1 ? (palco.width - img.width) / 2 : w.x - fx * img.width
                img.y = z === 1 ? (palco.height - img.height) / 2 : w.y - fy * img.height
            }
        }
    }

    // barra de baixo
    Item {
        id: barra
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 56
        Text {
            x: 16; anchors.verticalCenter: parent.verticalCenter
            width: (parent.width - centro.width) / 2 - 24
            text: { const i = v.indice(); return (i >= 0 && fotos.count > 1 ? (i + 1) + " de " + fotos.count + "   " : "") + (v.zoom > 1 ? Math.round(v.zoom * 100) + "%" : "") }
            color: "white"; opacity: 0.7; font.family: Tema.fonte; font.pixelSize: 12
            elide: Text.ElideRight
        }
        Row {
            id: centro
            anchors.centerIn: parent
            spacing: 8
            Rectangle {
                width: 40; height: 40; radius: Tema.raio * 0.55
                color: ba.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.06)
                opacity: fotos.count > 1 ? 1 : 0.35
                Glifo { anchors.centerIn: parent; nome: "back"; width: 18; height: 18; cor: "white" }
                MouseArea { id: ba; anchors.fill: parent; hoverEnabled: true; onClicked: v.passar(-1) }
            }
            Botao { texto: "Usar como wallpaper"; destaque: true; implicitHeight: 40; enabled: !!v.arquivo; onClicado: Estado.usarComoWallpaper(v.arquivo) }
            Rectangle {
                width: 40; height: 40; radius: Tema.raio * 0.55
                color: fa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.06)
                opacity: fotos.count > 1 ? 1 : 0.35
                Glifo { anchors.centerIn: parent; nome: "fwd"; width: 18; height: 18; cor: "white" }
                MouseArea { id: fa; anchors.fill: parent; hoverEnabled: true; onClicked: v.passar(1) }
            }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: [["open", "Abrir a pasta", () => Estado.abrirExplorador(v.pasta)], ["del", "Mover pra lixeira", () => v.lixeira()]]
                delegate: Rectangle {
                    required property var modelData
                    width: 36; height: 36; radius: Tema.raio * 0.5
                    color: ia.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                    Glifo { anchors.centerIn: parent; nome: modelData[0]; width: 17; height: 17; cor: "white" }
                    MouseArea { id: ia; anchors.fill: parent; hoverEnabled: true; onClicked: modelData[2]() }
                }
            }
        }
    }
    function centralizar() { img.x = (palco.width - img.width) / 2; img.y = (palco.height - img.height) / 2 }
    Connections { target: palco; function onWidthChanged() { if (v.zoom === 1) v.centralizar() } function onHeightChanged() { if (v.zoom === 1) v.centralizar() } }
    function lixeira() {
        if (!arquivo) return
        const a = arquivo
        if (fotos.count > 1) passar(1); else arquivo = ""
        Estado.rodar(["sh", "-c", 'gio trash -- "$1" || kioclient move "$1" trash:/', "sug", a]); Estado.som("lixeira")
    }

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Right || e.key === Qt.Key_Space) passar(1)
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backspace) passar(-1)
        else if (e.key === Qt.Key_Plus || e.key === Qt.Key_Equal) zoom = Math.min(8, zoom * 1.25)
        else if (e.key === Qt.Key_Minus) { zoom = Math.max(1, zoom / 1.25); if (zoom === 1) { img.x = (palco.width - img.width) / 2; img.y = (palco.height - img.height) / 2 } }
        else if (e.key === Qt.Key_0) { zoom = 1; centralizar() }
        else if (e.key === Qt.Key_Delete) lixeira()
        else if (e.key === Qt.Key_Escape || ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_W)) fecharPedido()
        else return
        e.accepted = true
    }
}
