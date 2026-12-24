// Layouts de janela, iguais aos do protótipo (estilo Windows 11):
//  - arrastando uma janela pro topo da tela aparece a barra de layouts; soltar numa parte encaixa a janela;
//  - Meta+Z mostra os layouts perto da janela atual;
//  - depois de encaixar, as outras partes perguntam "O que vai aqui?" com as janelas abertas.
// O KWin avisa onde está o mouse (script sug-layouts) e a ponte encaixa a janela.
import QtQuick

Item {
    id: lay
    property real telaX: 0          // onde esta tela fica no espaço do KWin
    property real telaY: 0
    property string modo: ""        // "" | arrasto | atalho | ajuda
    property var d: null            // último aviso do KWin
    property bool barraAberta: false
    property var quente: null       // [layout, parte] embaixo do mouse
    property var ajuda: null        // { layout, faltam: [partes], colocadas: [ids] }
    property alias painelItem: painel
    readonly property bool querTeclado: modo === "atalho" || modo === "ajuda"
    readonly property bool querMouse: modo === "atalho" || modo === "ajuda"
    readonly property var areaLocal: d ? Qt.rect(d.area.x - telaX, d.area.y - telaY, d.area.w, d.area.h) : Qt.rect(0, 0, width, height)

    function zonaRect(z) {
        const A = areaLocal, p = 6
        return Qt.rect(A.x + z[0] * A.width + p, A.y + z[1] * A.height + p, z[2] * A.width - 2 * p, z[3] * A.height - 2 * p)
    }
    function fechar() { modo = ""; barraAberta = false; quente = null; ajuda = null }

    // ---------- avisos do KWin ----------
    Connections {
        target: Estado
        function onLayoutsEvento(e) {
            // só a tela onde a janela está
            const cx = e.area.x + e.area.w / 2, cy = e.area.y + e.area.h / 2
            if (cx < lay.telaX || cx >= lay.telaX + lay.width || cy < lay.telaY || cy >= lay.telaY + lay.height) { if (lay.modo === "arrasto") lay.fechar(); return }
            lay.d = e
            if (e.fase === "atalho") { lay.ajuda = null; lay.quente = null; lay.modo = "atalho"; return }
            if (e.fase === "longe") { if (lay.modo === "arrasto") lay.fechar(); return }
            const x = e.x - lay.telaX, y = e.y - lay.telaY, A = lay.areaLocal
            if (e.fase === "passo") {
                lay.modo = "arrasto"
                const perto = y - A.y < 56 && Math.abs(x - (A.x + A.width / 2)) < Math.max(240, A.width * 0.3)
                if (perto) lay.barraAberta = true
                else if (y - A.y > 200) lay.barraAberta = false
                lay.quente = lay.barraAberta ? lay.acertar(x, y) : null
            } else if (e.fase === "fim") {
                const q = lay.barraAberta ? lay.acertar(x, y) : null
                lay.barraAberta = false; lay.quente = null
                if (q) lay.escolher(e.id, q[0], q[1]); else lay.fechar()
            }
        }
    }
    // se o KWin parar de avisar (soltou longe), some
    Timer { running: lay.modo === "arrasto"; interval: 2500; onTriggered: lay.fechar() }

    // qual parte de layout está embaixo do ponto
    property var partes: []
    function acertar(x, y) {
        for (let i = 0; i < partes.length; i++) {
            const p = partes[i]
            if (!p.item || !p.item.visible) continue
            const o = p.item.mapToItem(lay, 0, 0)
            if (x >= o.x && x <= o.x + p.item.width && y >= o.y && y <= o.y + p.item.height) return [p.l, p.z]
        }
        return null
    }
    function escolher(id, l, z) {
        Estado.encaixar(id, Estado.layouts[l][z])
        const faltam = Estado.layouts[l].map((_, i) => i).filter(i => i !== z)
        ajuda = { layout: l, faltam: faltam, colocadas: [id] }
        quente = null
        modo = outras().length ? "ajuda" : ""
        if (modo === "") ajuda = null
    }
    function outras() {
        if (!ajuda) return []
        return Estado.janelas.filter(j => ajuda.colocadas.indexOf(j.id) < 0)
    }
    function colocar(parte, j) {
        Estado.encaixar(j.id, Estado.layouts[ajuda.layout][parte])
        const a = { layout: ajuda.layout, faltam: ajuda.faltam.filter(i => i !== parte), colocadas: ajuda.colocadas.concat([j.id]) }
        ajuda = a
        if (!a.faltam.length || !outras().length) fechar()
    }

    Keys.onEscapePressed: fechar()
    focus: querTeclado

    // clique fora fecha (no Meta+Z e na ajuda)
    MouseArea { anchors.fill: parent; enabled: lay.querMouse; onClicked: lay.fechar() }

    // ---------- prévia de onde a janela vai ----------
    Rectangle {
        id: previa
        readonly property var r: lay.quente ? lay.zonaRect(Estado.layouts[lay.quente[0]][lay.quente[1]]) : Qt.rect(0, 0, 0, 0)
        x: r.x; y: r.y; width: r.width; height: r.height
        radius: Tema.raio
        color: Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.22)
        border.width: 2; border.color: Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.8)
        opacity: lay.quente ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Behavior on x { enabled: previa.opacity > 0; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: previa.opacity > 0; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on width { enabled: previa.opacity > 0; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on height { enabled: previa.opacity > 0; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }

    // ---------- o painel de layouts (no topo ao arrastar; perto da janela no Meta+Z) ----------
    Item {
        id: painel
        readonly property bool noTopo: lay.modo === "arrasto"
        readonly property bool aberto: (lay.modo === "arrasto" && lay.barraAberta) || lay.modo === "atalho"
        readonly property int miniL: noTopo ? 82 : 96
        width: grade.width + 24
        height: grade.height + rotulo.height + 8 + 22
        x: {
            if (noTopo || !lay.d) return Math.max(8, Math.min(lay.width - width - 8, lay.areaLocal.x + (lay.areaLocal.width - width) / 2))
            const j = lay.d.janela, cx = j.x - lay.telaX + j.w - 110
            return Math.max(8, Math.min(lay.width - width - 8, cx - width / 2))
        }
        y: {
            if (noTopo || !lay.d) return lay.areaLocal.y + 12
            const j = lay.d.janela
            return Math.max(8, Math.min(lay.height - height - 8, j.y - lay.telaY + 40))
        }
        opacity: aberto ? 1 : 0
        visible: opacity > 0
        transform: [
            Translate { y: painel.aberto ? 0 : (painel.noTopo ? -10 : -6); Behavior on y { NumberAnimation { duration: 220 * Tema.velocidade; easing.type: Easing.OutCubic } } },
            Scale { origin.x: painel.width / 2; origin.y: 0; xScale: painel.aberto ? 1 : 0.97; yScale: xScale; Behavior on xScale { NumberAnimation { duration: 220 * Tema.velocidade; easing.type: Easing.OutCubic } } }
        ]
        Behavior on opacity { NumberAnimation { duration: 180 * Tema.velocidade } }

        Vidro { anchors.fill: parent; raio: Tema.raio; gx: painel.x; gy: painel.y; tw: lay.width; th: lay.height; opacidade: Math.max(Tema.pa, 0.88) }
        MouseArea { anchors.fill: parent }   // não fecha ao clicar no painel
        Text {
            id: rotulo
            x: 14; y: 10
            text: "Layouts"
            color: Tema.mut
            font.family: Tema.fonte; font.pixelSize: 13
        }
        Grid {
            id: grade
            x: 12; y: rotulo.y + rotulo.height + 8
            columns: painel.noTopo ? 6 : 3
            spacing: 10
            Repeater {
                model: Estado.layouts
                delegate: Rectangle {
                    id: mini
                    required property var modelData
                    required property int index
                    width: painel.miniL; height: Math.round(painel.miniL * 10 / 16)
                    radius: 7
                    color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.07)
                    border.width: 1; border.color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.14)
                    Repeater {
                        model: mini.modelData
                        delegate: Rectangle {
                            id: parte
                            required property var modelData
                            required property int index
                            readonly property bool acesa: (lay.quente && lay.quente[0] === mini.index && lay.quente[1] === index) || pa.containsMouse
                            x: modelData[0] * mini.width; y: modelData[1] * mini.height
                            width: modelData[2] * mini.width; height: modelData[3] * mini.height
                            color: "transparent"
                            Rectangle {
                                anchors.fill: parent; anchors.margins: 2
                                radius: 5
                                color: parte.acesa ? Tema.acc : Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.2)
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                            MouseArea {
                                id: pa
                                anchors.fill: parent
                                hoverEnabled: lay.modo === "atalho"
                                enabled: lay.modo === "atalho"
                                onClicked: if (lay.d) lay.escolher(lay.d.id, mini.index, parte.index)
                            }
                            Component.onCompleted: lay.partes = lay.partes.concat([{ item: parte, l: mini.index, z: index }])
                            Component.onDestruction: lay.partes = lay.partes.filter(p => p.item !== parte)
                        }
                    }
                }
            }
        }
    }

    // ---------- "O que vai aqui?": as outras partes do layout com as janelas abertas ----------
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: lay.modo === "ajuda" ? 0.25 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }
    Repeater {
        model: lay.modo === "ajuda" && lay.ajuda ? lay.ajuda.faltam : []
        delegate: Item {
            id: caixa
            required property var modelData
            required property int index
            readonly property var r: lay.zonaRect(Estado.layouts[lay.ajuda.layout][modelData])
            x: r.x; y: r.y; width: r.width; height: r.height
            opacity: 0; scale: 0.97
            Component.onCompleted: entra.start()
            ParallelAnimation {
                id: entra
                PauseAnimation { duration: 120 + caixa.index * 50 }
                NumberAnimation { target: caixa; property: "opacity"; to: 1; duration: 260; easing.type: Easing.OutCubic }
                NumberAnimation { target: caixa; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutCubic }
            }
            Vidro { sempreImitar: true; anchors.fill: parent; raio: Tema.raio; gx: caixa.x; gy: caixa.y; tw: lay.width; th: lay.height; opacidade: Math.max(Tema.pa, 0.8) }
            // borda tracejada na cor do tema
            Canvas {
                anchors.fill: parent
                property color cor: Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.7)
                onCorChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); c.reset()
                    c.strokeStyle = cor; c.lineWidth = 1.5; c.setLineDash([6, 5])
                    const r = Tema.raio, w = width - 1.5, h = height - 1.5
                    c.beginPath(); c.roundedRect(0.75, 0.75, w, h, r, r); c.stroke()
                }
            }
            MouseArea { anchors.fill: parent }   // clique dentro da caixa não fecha
            Text {
                id: pergunta
                x: 14; y: 14
                text: "O que vai aqui?"
                color: Tema.mut
                font.family: Tema.fonte; font.pixelSize: 13
            }
            Flickable {
                x: 14; y: pergunta.y + pergunta.height + 10
                width: parent.width - 28; height: parent.height - y - 14
                contentHeight: fluxo.height
                clip: true
                Flow {
                    id: fluxo
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: lay.outras()
                        delegate: Rectangle {
                            id: opc
                            required property var modelData
                            width: Math.max(130, Math.min(fluxo.width, 220)); height: 40
                            radius: Tema.raio * 0.6
                            color: oa.containsMouse ? Tema.hov : Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.06)
                            border.width: 1; border.color: oa.containsMouse ? Tema.acc : "transparent"
                            Row {
                                x: 10; anchors.verticalCenter: parent.verticalCenter
                                spacing: 8
                                Image { source: Estado.iconeDaJanela(opc.modelData); width: 22; height: 22; sourceSize: Qt.size(44, 44); anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    width: opc.width - 50
                                    text: opc.modelData.titulo
                                    color: Tema.ink
                                    font.family: Tema.fonte; font.pixelSize: 13
                                    elide: Text.ElideRight
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            MouseArea { id: oa; anchors.fill: parent; hoverEnabled: true; onClicked: lay.colocar(caixa.modelData, opc.modelData) }
                        }
                    }
                }
            }
        }
    }
}
