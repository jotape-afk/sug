// A barra do protótipo: medidores na esquerda; menu, apps, wallpapers e mosaico no meio;
// música tocando, botão do Windows, rede e volume, relógio e "mostrar área de trabalho" na direita.
import QtQuick
import QtQuick.Layouts

Item {
    id: barra
    property real telaW: 1920
    property real telaH: 1080
    property real gx: 10
    property real gy: telaH - Tema.barh - 10
    property var janela: null        // a janela da barra (pros menus da bandeja)
    property alias bandeja: areaBandeja

    readonly property bool colada: Estado.cfg.barra === "colada"
    readonly property real raioBarra: colada ? 0 : Tema.raio * 1.15
    // formato "Ilhas": em vez de uma barra inteira, três pedaços de vidro (medidores, apps e bandeja)
    readonly property bool ilhas: Estado.cfg.barra === "ilhas" && !Tema.y2k
    property alias ilhaEsq: ilhaEsq
    property alias ilhaMeio: ilhaMeio
    property alias ilhaDir: ilhaDir
    Vidro { visible: !Tema.y2k && !barra.ilhas; anchors.fill: parent; raio: barra.raioBarra; gx: barra.gx; gy: barra.gy; tw: barra.telaW; th: barra.telaH }
    Item {
        id: ilhaEsq
        visible: barra.ilhas && medidores.visible
        x: medidores.x - 14; y: 0; width: medidores.width + 28; height: parent.height
        Vidro { anchors.fill: parent; raio: barra.raioBarra; gx: barra.gx + ilhaEsq.x; gy: barra.gy; tw: barra.telaW; th: barra.telaH }
    }
    Item {
        id: ilhaMeio
        visible: barra.ilhas
        x: apps.x - 4; y: 0; width: apps.width + 8; height: parent.height
        Vidro { anchors.fill: parent; raio: barra.raioBarra; gx: barra.gx + ilhaMeio.x; gy: barra.gy; tw: barra.telaW; th: barra.telaH }
    }
    Item {
        id: ilhaDir
        visible: barra.ilhas
        x: areaBandeja.x - 4; y: 0; width: areaBandeja.width + 8; height: parent.height
        Vidro { anchors.fill: parent; raio: barra.raioBarra; gx: barra.gx + ilhaDir.x; gy: barra.gy; tw: barra.telaW; th: barra.telaH }
    }
    // Anos 2000: barra de plástico brilhante da cor do tema
    Rectangle {
        visible: Tema.y2k
        anchors.fill: parent
        radius: barra.raioBarra
        color: Qt.darker(Tema.acc, 1.2)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.45)
        Rectangle {
            anchors.fill: parent; anchors.margins: 1; radius: Math.max(0, parent.radius - 1)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.5) }
                GradientStop { position: 0.48; color: Qt.rgba(1, 1, 1, 0.1) }
                GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.12) }
                GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.06) }
            }
        }
    }

    // ---------- esquerda: medidores ----------
    Row {
        id: medidores
        anchors.left: Estado.cfg.alinhar === "esquerda" ? apps.right : parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16
        visible: Estado.cfg.medidores && barra.width > 860
        readonly property var u: Estado.uso
        Repeater {
            model: [
                ["CPU", medidores.u.cpu === null || medidores.u.cpu === undefined ? "—" : Math.round(medidores.u.cpu) + "%"],
                ["GPU", medidores.u.gpu === null || medidores.u.gpu === undefined ? "—" : Math.round(medidores.u.gpu) + "%"],
                ["RAM", medidores.u.ram === null || medidores.u.ram === undefined ? "—" : medidores.u.ram.toFixed(1).replace(".", ",") + " GB"],
                ["", medidores.u.temp === null || medidores.u.temp === undefined ? "" : Math.round(medidores.u.temp) + "°C"]
            ]
            delegate: Row {
                visible: modelData[1] !== ""
                spacing: 5
                Text { visible: modelData[0] !== ""; text: modelData[0]; color: Tema.mutBarra; opacity: Tema.y2k ? 0.75 : 1; font.family: Tema.mono; font.pixelSize: 13; font.weight: Font.Medium }
                Text { text: modelData[1]; color: Tema.inkBarra; font.family: Tema.mono; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; width: Math.max(implicitWidth, 13 * 2.3 * 0.6) }
            }
        }
        MouseArea { width: 1; height: 1 }
    }
    MouseArea {
        anchors.fill: medidores
        onClicked: Estado.rodar(["sug", "tarefas"])
    }

    // ---------- meio: menu, apps, wallpapers, mosaico ----------
    Row {
        id: apps
        anchors.verticalCenter: parent.verticalCenter
        x: Estado.cfg.alinhar === "esquerda" ? 6 : Math.round((parent.width - width) / 2)
        Behavior on x { enabled: barra.animarMover; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        spacing: 2
        // app que abriu: aparece crescendo; os outros deslizam pro lado
        add: Transition {
            enabled: barra.animarMover
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            NumberAnimation { property: "scale"; from: 0.6; to: 1; duration: 260; easing.type: Easing.OutBack }
        }
        move: Transition {
            enabled: barra.animarMover
            NumberAnimation { properties: "x"; duration: 240; easing.type: Easing.OutCubic }
        }

        BotaoApp {
            icone: ""
            iniciar: true
            aberto: Estado.menuAberto
            dica: "Menu iniciar"
            onClicado: { Estado.carrosselAberto = false; Estado.menuAberto = !Estado.menuAberto }
        }
        // modelo estável: os botões não são recriados a cada mudança (sem piscar), e mudar de lugar é animado
        Repeater {
            model: ListModel { id: modelo }
            delegate: BotaoApp {
                id: bt
                required property string chave
                required property string ico
                required property bool fixo
                required property string json
                required property int index
                readonly property var g: JSON.parse(json)
                icone: ico
                reordenavel: fixo
                // enquanto outro fixado é arrastado, este abre espaço pra ele
                desloc: !fixo || barra.arrastaDe < 0 || index === barra.arrastaDe ? 0
                    : (barra.arrastaDe < barra.arrastaPara && index > barra.arrastaDe && index <= barra.arrastaPara) ? -46
                    : (barra.arrastaDe > barra.arrastaPara && index < barra.arrastaDe && index >= barra.arrastaPara) ? 46 : 0
                animarDesloc: barra.animarDesloc
                onEntrou: dicaTimer.mostrar(g, bt)
                onSaiu: dicaTimer.esconder()
                onMenu: { Estado.dica = null; Estado.menuApp = { x: barra.xNaTela(bt), grupo: g } }
                onArrastou: (dx) => { barra.arrastaDe = index; barra.arrastaPara = Math.max(0, Math.min(barra.nFixos - 1, index + Math.round(dx / 46))) }
                onSoltou: (dx) => barra.soltar(bt)
                dica: g.nome
                rodando: g.janelas.length > 0
                focada: g.janelas.some(j => j.ativa && !j.min)
                onClicado: barra.clicarGrupo(g)
                onFechar: g.janelas.forEach(j => Estado.janela("fechar", j.id))
            }
        }
        Rectangle { width: 1; height: 24; color: Tema.claro && !Tema.y2k ? Qt.rgba(0, 0, 0, 0.18) : Qt.rgba(1, 1, 1, 0.18); anchors.verticalCenter: parent.verticalCenter; anchors.margins: 5 }
        Item { width: 5; height: 1 }
        BotaoApp {
            glifo: "img"
            dica: "Wallpapers (Win+W)"
            aberto: Estado.carrosselAberto
            onClicado: { Estado.menuAberto = false; Estado.carrosselAberto = !Estado.carrosselAberto }
            onRoda: (d, x) => Estado.passo(d, (barra.gx + apps.x + x) / barra.telaW, 1)
        }
        BotaoApp {
            glifo: "tile"
            dica: "Mosaico (Win+T)"
            onClicado: Estado.atalhoKwin("SUG Mosaico")
        }
    }

    // ---------- direita: bandeja ----------
    Row {
        id: areaBandeja
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Tocando { anchors.verticalCenter: parent.verticalCenter }

        Botao {
            naBarra: true
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: lw.implicitWidth + 18
            onClicado: Estado.rodar(["sug-windows"])
            Row {
                id: lw
                anchors.centerIn: parent
                spacing: 8
                Image { source: Tema.iconeSug("win"); width: 24; height: 24; sourceSize: Qt.size(48, 48); anchors.verticalCenter: parent.verticalCenter }
                Text { text: "Windows"; color: Tema.inkBarra; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
            }
        }

        Icones { janela: barra.janela; anchors.verticalCenter: parent.verticalCenter }

        Botao {
            naBarra: true
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: rw.implicitWidth + 18
            ligado: Estado.painel === "rapidos"
            onClicado: Estado.painel = Estado.painel === "rapidos" ? "" : "rapidos"
            Row {
                id: rw
                anchors.centerIn: parent
                spacing: 8
                Glifo { nome: "wifi"; cor: Tema.inkBarra; anchors.verticalCenter: parent.verticalCenter }
                Volume { anchors.verticalCenter: parent.verticalCenter }
            }
        }

        Relogio { anchors.verticalCenter: parent.verticalCenter }

        // mostrar a área de trabalho
        Rectangle {
            width: 10; height: 40
            anchors.verticalCenter: parent.verticalCenter
            color: pk.containsMouse ? Tema.hov : "transparent"
            Rectangle { width: 1; height: parent.height; color: Qt.rgba(1, 1, 1, 0.18) }
            MouseArea { id: pk; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.atalhoKwin("Show Desktop") }
        }
    }

    // posição (centro) de um botão na tela, pra prévia e o menu aparecerem em cima dele
    function xNaTela(item) { return barra.gx + item.mapToItem(barra, item.width / 2, 0).x }
    Timer {
        id: dicaTimer
        interval: 450
        property var g: null
        property var item: null
        function mostrar(grupo, it) { g = grupo; item = it; restart(); fechar.stop() }
        function esconder() { stop(); fechar.restart() }
        onTriggered: if (g && item && !Estado.menuAberto) Estado.mostrarDica(g, barra.xNaTela(item))
    }
    // espera um pouco antes de fechar: dá tempo do mouse ir da barra até a prévia
    Timer { id: fechar; interval: 350; onTriggered: if (!Estado.dicaComMouse) Estado.esconderDica() }

    // ---------- arrastar pra reordenar ----------
    property int arrastaDe: -1
    property int arrastaPara: -1
    property bool animarMover: true
    property bool animarDesloc: true
    readonly property int nFixos: grupos.filter(x => x.fixo).length
    function soltar(bt) {
        const de = arrastaDe, para = arrastaPara
        if (de < 0) { bt.assentar(0); return }
        // primeiro o ícone desliza até o lugar novo; depois a ordem muda de verdade, sem nenhum salto
        bt.assentar((para - de) * 46)
        confirmar.bt = bt; confirmar.de = de; confirmar.para = para
        confirmar.restart()
    }
    Timer {
        id: confirmar
        interval: 190
        property var bt: null
        property int de: -1
        property int para: -1
        onTriggered: {
            barra.animarMover = false
            barra.animarDesloc = false
            if (de !== para) Estado.moverFixado(de, para)
            barra.arrastaDe = -1; barra.arrastaPara = -1
            if (bt) bt.zerar()
            Qt.callLater(() => { barra.animarMover = true; barra.animarDesloc = true })
        }
    }

    function sincronizar() {
        const L = grupos
        for (let i = 0; i < L.length; i++) {
            const ch = L[i].chave, js = JSON.stringify(L[i]), ic = String(L[i].icone)
            let j = -1
            for (let k = i; k < modelo.count; k++) if (modelo.get(k).chave === ch) { j = k; break }
            if (j < 0) { modelo.insert(i, { chave: ch, ico: ic, fixo: !!L[i].fixo, json: js }); continue }
            if (j !== i) modelo.move(j, i, 1)
            const o = modelo.get(i)
            if (o.json !== js) modelo.setProperty(i, "json", js)
            if (o.ico !== ic) modelo.setProperty(i, "ico", ic)
            if (o.fixo !== !!L[i].fixo) modelo.setProperty(i, "fixo", !!L[i].fixo)
        }
        while (modelo.count > L.length) modelo.remove(modelo.count - 1)
    }
    onGruposChanged: sincronizar()
    Component.onCompleted: sincronizar()

    // ---------- apps fixos + janelas abertas, juntados por app ----------
    function chave(j) { return (j.app || j.classe || "").toLowerCase() }
    readonly property var grupos: {
        const L = [], usadas = {}
        const casa = (a, j) => {
            const k = chave(j), id = a.id.toLowerCase()
            return k === id || k === id.split(".").pop() || (j.classe || "").toLowerCase() === id.split(".").pop()
        }
        Estado.barraFixos.forEach(a => {
            const js = Estado.janelas.filter(j => !usadas[j.id] && casa(a, j))
            js.forEach(j => usadas[j.id] = 1)
            L.push({ chave: "app:" + a.id, nome: a.nome, icone: Estado.icone(a.id, a.icone), app: a, janelas: js, fixo: true })
        })
        Estado.janelas.forEach(j => {
            if (usadas[j.id]) return
            const k = chave(j)
            let g = L.find(x => !x.app && x.k === k)
            if (!g) {
                const a = Estado.appPorId[j.app]
                g = { chave: "k:" + k, k: k, nome: a ? a.nome : (j.classe || j.titulo), icone: Estado.icone(j.app, a ? a.icone : (j.app || j.classe)), app: a || null, janelas: [], fixo: false }
                L.push(g)
            }
            g.janelas.push(j)
        })
        return L
    }
    function clicarGrupo(g) {
        if (g.app && g.app.id === "sug-ajustes") { Estado.ajustesAberto = !Estado.ajustesAberto; return }
        if (!g.janelas.length) { Estado.abrirApp(g.app); return }
        if (g.janelas.length === 1) { Estado.janela("ativar", g.janelas[0].id); return }
        const i = g.janelas.findIndex(j => j.ativa && !j.min)
        Estado.janela("focar", g.janelas[(i + 1) % g.janelas.length].id)
    }
}
