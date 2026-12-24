// Boas-vindas no primeiro uso, igual ao protótipo: quatro passos (bem-vindo, estilo, wallpaper e ícones).
// Tudo dá pra mudar depois em Ajustes.
import QtQuick

Item {
    id: w
    property int passo: 0
    readonly property int total: 4
    signal terminou()
    focus: true
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Right) { avancar(); e.accepted = true }
        else if (e.key === Qt.Key_Left && passo > 0) { passo--; e.accepted = true }
        else if (e.key === Qt.Key_Escape) { w.terminou(); e.accepted = true }
    }
    function avancar() { if (passo === total - 1) w.terminou(); else passo++ }

    Rectangle { anchors.fill: parent; color: "black"; opacity: 0.45 }
    Item {
        id: cartao
        width: Math.min(720, parent.width - 40)
        height: Math.min(560, parent.height - 40)
        anchors.centerIn: parent
        Vidro { anchors.fill: parent; raio: Tema.raio * 1.2; gx: cartao.x; gy: cartao.y; tw: w.width; th: w.height; opacidade: Math.min(1, Tema.pa + 0.1) }
        Item {
            id: corpo
            x: 34; y: 30
            width: parent.width - 68
            height: parent.height - 30 - rodape.height - 16
            clip: true
            Loader {
                id: conteudo
                width: parent.width
                sourceComponent: [p0, p1, p2, p3][w.passo]
                onLoaded: { entra.restart() }
                Translate { id: tr }
                transform: tr
            }
            ParallelAnimation {
                id: entra
                NumberAnimation { target: conteudo; property: "opacity"; from: 0; to: 1; duration: 300 }
                NumberAnimation { target: tr; property: "x"; from: 18; to: 0; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
            }
        }
        Item {
            id: rodape
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 22 }
            height: 40
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 7
                Repeater {
                    model: w.total
                    delegate: Rectangle { required property int index; width: index === w.passo ? 22 : 8; height: 8; radius: 4; color: index === w.passo ? Tema.acc : Tema.sel; Behavior on width { NumberAnimation { duration: 220 } } }
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Botao { visible: w.passo > 0; texto: "Voltar"; implicitHeight: 36; border.width: 1; border.color: Tema.linha; onClicado: w.passo-- }
                Botao { texto: w.passo === w.total - 1 ? "Começar" : "Próximo"; destaque: true; implicitHeight: 36; onClicado: w.avancar() }
            }
        }
    }

    // ---------- passos ----------
    Component {
        id: p0
        Column {
            spacing: 16
            Item { width: 1; height: 30 }
            Row {
                spacing: 16
                Image { source: Tema.iconeSug("start"); width: 72; height: 72; sourceSize: Qt.size(144, 144) }
                Text { text: "SUG"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 64; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
            }
            Text { text: "Bem-vindo ao SUG"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 30; font.weight: Font.DemiBold }
            Text { width: corpo.width; text: "So us guri. Em quatro passos ele fica do seu jeito, e tudo dá pra mudar depois em Ajustes."; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 16; wrapMode: Text.WordWrap }
        }
    }
    Component {
        id: p1
        Column {
            spacing: 16
            Text { text: "Escolha o estilo"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 28; font.weight: Font.DemiBold }
            Row {
                spacing: 12
                Repeater {
                    model: [["vidro", "Vidro", "O estilo do vídeo"], ["anos2000", "Anos 2000", "Brilho e plástico"], ["solido", "Sólido", "Sem transparência, mais leve"]]
                    delegate: Rectangle {
                        required property var modelData
                        width: (corpo.width - 24) / 3; height: 170
                        radius: Tema.raio * 0.7
                        readonly property bool on: Estado.cfg.estilo === modelData[0]
                        color: on ? Tema.sel : ea.containsMouse ? Tema.hov : "transparent"
                        border.width: on ? 2 : 1; border.color: on ? Tema.acc : Tema.linha
                        Item {
                            id: pv
                            x: 10; y: 10; width: parent.width - 20; height: 96
                            Image { id: pvi; anchors.fill: parent; source: Estado.wallUrl; sourceSize: Qt.size(300, 170); fillMode: Image.PreserveAspectCrop; visible: false; layer.enabled: true }
                            Rectangle { id: pvm; anchors.fill: parent; radius: 8; visible: false; layer.enabled: true }
                            Arredondado { anchors.fill: parent; fonte: pvi; mascara: pvm }
                            Rectangle {
                                x: 16; y: 12; width: parent.width - 32; height: 56; radius: modelData[0] === "anos2000" ? 5 : 7
                                color: modelData[0] === "solido" ? Tema.pnl : modelData[0] === "anos2000" ? "#eef3f7" : Qt.rgba(Tema.pnl.r, Tema.pnl.g, Tema.pnl.b, 0.62)
                                border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.2)
                                Rectangle { visible: modelData[0] === "anos2000"; width: parent.width; height: 10; radius: 5; color: Tema.acc }
                            }
                        }
                        Column {
                            x: 12; y: pv.y + pv.height + 10
                            Text { text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 15; font.weight: Font.DemiBold }
                            Text { text: modelData[2]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12 }
                        }
                        MouseArea { id: ea; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.mudarEstilo(modelData[0]) }
                    }
                }
            }
            Row {
                spacing: 8
                Repeater {
                    model: [["escuro", "Escuro"], ["claro", "Claro"]]
                    delegate: Botao { required property var modelData; texto: modelData[1]; implicitHeight: 36; destaque: Estado.cfg.tema === modelData[0]; border.width: 1; border.color: Tema.linha; onClicado: Estado.ajustar({ tema: modelData[0] }) }
                }
            }
        }
    }
    Component {
        id: p2
        Column {
            spacing: 12
            Text { text: "Escolha o wallpaper"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 28; font.weight: Font.DemiBold }
            Text { text: "As cores do sistema seguem a foto."; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 15 }
            Grid {
                width: corpo.width
                columns: 5
                spacing: 8
                readonly property real cw: (width - 32) / 5
                Repeater {
                    model: Estado.walls.slice(0, 14)
                    delegate: Item {
                        required property var modelData
                        width: parent.cw; height: width * 0.62
                        Image { id: mi; anchors.fill: parent; source: "file://" + encodeURI(modelData.mini || modelData.imagem); sourceSize: Qt.size(220, 140); fillMode: Image.PreserveAspectCrop; visible: false; layer.enabled: true; asynchronous: true }
                        Rectangle { id: mm; anchors.fill: parent; radius: 8; visible: false; layer.enabled: true }
                        Arredondado { anchors.fill: parent; fonte: mi; mascara: mm }
                        Rectangle { anchors.fill: parent; radius: 8; color: "transparent"; border.width: modelData.imagem === Estado.wallImagem ? 3 : 0; border.color: Tema.acc }
                        MouseArea { anchors.fill: parent; onClicked: (m) => { const p = mapToItem(null, m.x, m.y); Estado.aplicarWall(modelData.imagem, undefined, p.x / w.width, p.y / w.height) } }
                    }
                }
                Rectangle {
                    width: parent.cw; height: width * 0.62
                    radius: 8; color: Tema.hov; border.width: 1; border.color: Tema.linha
                    Column { anchors.centerIn: parent; spacing: 2; Glifo { nome: "plus"; anchors.horizontalCenter: parent.horizontalCenter } Text { text: "Sua foto"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 12 } }
                    MouseArea { anchors.fill: parent; onClicked: Estado.adicionarFotos() }
                }
            }
        }
    }
    Component {
        id: p3
        Column {
            spacing: 14
            Text { text: "Escolha os ícones"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 28; font.weight: Font.DemiBold }
            Grid {
                columns: 2
                spacing: 10
                Repeater {
                    model: Tema.pacotes
                    delegate: Rectangle {
                        id: cp
                        required property var modelData
                        width: (corpo.width - 10) / 2; height: 88
                        radius: Tema.raio * 0.7
                        readonly property bool on: Estado.cfg.icones === modelData[0]
                        color: on ? Tema.sel : pa.containsMouse ? Tema.hov : "transparent"
                        border.width: on ? 2 : 1; border.color: on ? Tema.acc : Tema.linha
                        Row {
                            x: 12; y: 10; spacing: 4
                            Repeater { model: ["files", "music", "term", "notes", "settings", "win"]; delegate: Image { required property var modelData; source: Tema.iconeSug(modelData, cp.modelData[0]); width: 32; height: 32; sourceSize: Qt.size(64, 64) } }
                        }
                        Column {
                            x: 14; y: 50
                            Text { text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.DemiBold }
                        }
                        MouseArea { id: pa; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.ajustar({ icones: modelData[0] }) }
                    }
                }
            }
        }
    }
}
