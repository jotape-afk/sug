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

    Vidro { anchors.fill: parent; raio: Tema.raio * 1.15; gx: barra.gx; gy: barra.gy; tw: barra.telaW; th: barra.telaH }

    // ---------- esquerda: medidores ----------
    Row {
        id: medidores
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16
        visible: barra.width > 860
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
                Text { visible: modelData[0] !== ""; text: modelData[0]; color: Tema.mut; font.family: Tema.mono; font.pixelSize: 13; font.weight: Font.Medium }
                Text { text: modelData[1]; color: Tema.ink; font.family: Tema.mono; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignRight; width: Math.max(implicitWidth, 13 * 2.3 * 0.6) }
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
        anchors.centerIn: parent
        spacing: 2

        BotaoApp {
            icone: ""
            iniciar: true
            aberto: Estado.menuAberto
            dica: "Menu iniciar"
            onClicado: { Estado.carrosselAberto = false; Estado.menuAberto = !Estado.menuAberto }
        }
        Repeater {
            model: barra.grupos
            delegate: BotaoApp {
                required property var modelData
                icone: modelData.icone
                dica: modelData.nome
                rodando: modelData.janelas.length > 0
                focada: modelData.janelas.some(j => j.ativa && !j.min)
                onClicado: barra.clicarGrupo(modelData)
                onFechar: modelData.janelas.forEach(j => Estado.janela("fechar", j.id))
            }
        }
        Rectangle { width: 1; height: 24; color: Qt.rgba(1, 1, 1, 0.18); anchors.verticalCenter: parent.verticalCenter; anchors.margins: 5 }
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
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: lw.implicitWidth + 18
            onClicado: Estado.rodar(["sug-windows"])
            Row {
                id: lw
                anchors.centerIn: parent
                spacing: 8
                Image { source: Qt.resolvedUrl("icones/win.svg"); width: 24; height: 24; sourceSize: Qt.size(48, 48); anchors.verticalCenter: parent.verticalCenter }
                Text { text: "Windows"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
            }
        }

        Icones { janela: barra.janela; anchors.verticalCenter: parent.verticalCenter }

        Botao {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: rw.implicitWidth + 18
            onClicado: Estado.rodar(["systemsettings", "kcm_networkmanagement"])
            Row {
                id: rw
                anchors.centerIn: parent
                spacing: 8
                Glifo { nome: "wifi"; anchors.verticalCenter: parent.verticalCenter }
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
            L.push({ nome: a.nome, icone: Estado.icone(a.id, a.icone), app: a, janelas: js })
        })
        Estado.janelas.forEach(j => {
            if (usadas[j.id]) return
            const k = chave(j)
            let g = L.find(x => !x.app && x.k === k)
            if (!g) {
                const a = Estado.appPorId[j.app]
                g = { k: k, nome: a ? a.nome : (j.classe || j.titulo), icone: Estado.icone(j.app, a ? a.icone : (j.app || j.classe)), app: a || null, janelas: [] }
                L.push(g)
            }
            g.janelas.push(j)
        })
        return L
    }
    function clicarGrupo(g) {
        if (!g.janelas.length) { Estado.abrirApp(g.app); return }
        if (g.janelas.length === 1) { Estado.janela("ativar", g.janelas[0].id); return }
        const i = g.janelas.findIndex(j => j.ativa && !j.min)
        Estado.janela("focar", g.janelas[(i + 1) % g.janelas.length].id)
    }
}
