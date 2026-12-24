// Gerenciador de tarefas do SUG, igual ao "Monitor" do protótipo: três gráficos (processador, placa de vídeo
// e memória) em cima e os programas abertos embaixo, com o quanto cada um usa. "Finalizar tarefa" fecha o
// programa escolhido. Os números vêm do sistema de verdade (ponte do SUG e /usr/libexec/sug/processos).
import QtQuick
import Quickshell.Io

Item {
    id: t
    readonly property string titulo: "Gerenciador de tarefas"
    signal fecharPedido()
    focus: true

    // histórico dos últimos 60 pontos (um a cada leitura da ponte)
    property var hist: ({ cpu: [], gpu: [], ram: [] })
    Connections {
        target: Estado
        function onUsoChanged() {
            const u = Estado.uso, h = t.hist
            const add = (L, v) => { const n = L.concat([v === null || v === undefined ? 0 : v]); return n.length > 60 ? n.slice(n.length - 60) : n }
            t.hist = { cpu: add(h.cpu, u.cpu), gpu: add(h.gpu, u.gpu), ram: add(h.ram, u.ram !== null && u.ramTotal ? u.ram / u.ramTotal * 100 : 0) }
        }
    }

    property var procs: []
    property int escolhido: -1          // pid
    property string ordem: "cpu"
    Process {
        id: lerProcs
        command: ["/usr/libexec/sug/processos"]
        stdout: StdioCollector { onStreamFinished: { try { t.procs = JSON.parse(this.text) } catch (x) {} } }
    }
    Timer { running: t.visible; repeat: true; interval: 2000; triggeredOnStart: true; onTriggered: if (!lerProcs.running) lerProcs.running = true }
    readonly property var ordenados: {
        const L = procs.slice()
        if (ordem === "mem") L.sort((a, b) => b.mem - a.mem)
        else if (ordem === "nome") L.sort((a, b) => a.nome.localeCompare(b.nome))
        else L.sort((a, b) => b.cpu - a.cpu || b.mem - a.mem)
        return L
    }
    function mb(b) { const m = b / 1048576; return m >= 1024 ? (m / 1024).toFixed(1).replace(".", ",") + " GB" : Math.round(m) + " MB" }
    function finalizar() {
        if (escolhido < 0) return
        Estado.rodar(["/usr/libexec/sug/processos", "kill", String(escolhido)])
        procs = procs.filter(p => p.pid !== escolhido); escolhido = -1
    }

    Rectangle { anchors.fill: parent; color: Tema.vidro(Tema.solido ? 1 : Estado.desfoqueReal ? Math.max(Tema.pa, 0.82) : 0.95) }

    // ---------- gráficos ----------
    Row {
        id: graficos
        x: 14; y: 14
        width: parent.width - 28; height: 138
        spacing: 10
        Repeater {
            model: [
                ["Processador", "cpu", Estado.uso.cpu === null || Estado.uso.cpu === undefined ? "—" : Math.round(Estado.uso.cpu) + "%", Estado.uso.temp ? Math.round(Estado.uso.temp) + "°C" : ""],
                ["Placa de vídeo", "gpu", Estado.uso.gpu === null || Estado.uso.gpu === undefined ? "—" : Math.round(Estado.uso.gpu) + "%", ""],
                ["Memória", "ram", Estado.uso.ram === null || Estado.uso.ram === undefined ? "—" : Estado.uso.ram.toFixed(1).replace(".", ",") + " GB", Estado.uso.ramTotal ? "de " + Estado.uso.ramTotal.toFixed(0) + " GB" : ""]
            ]
            delegate: Rectangle {
                required property var modelData
                width: (graficos.width - 20) / 3; height: graficos.height
                radius: Tema.raio * 0.8
                color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.05)
                border.width: 1; border.color: Tema.linha
                Text { x: 14; y: 12; text: modelData[0]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13 }
                Row {
                    x: 14; y: 32; spacing: 8
                    Text { text: modelData[2]; color: Tema.ink; font.family: Tema.mono; font.pixelSize: 22; font.weight: Font.Medium }
                    Text { text: modelData[3]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12; anchors.baseline: parent.children[0].baseline }
                }
                Canvas {
                    id: cv
                    x: 1; y: 70; width: parent.width - 2; height: parent.height - 71
                    property var dados: t.hist[modelData[1]]
                    property color cor: Tema.acc
                    onDadosChanged: requestPaint()
                    onCorChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); c.reset()
                        const d = dados || [], W = width, H = height
                        if (d.length < 2) return
                        const mx = modelData[1] === "ram" ? 100 : Math.max(20, ...d) * 1.2
                        c.beginPath()
                        d.forEach((v, i) => { const x = W - (d.length - 1 - i) * W / 59, y = H - v / mx * (H - 4); if (i) c.lineTo(x, y); else c.moveTo(x, y) })
                        c.strokeStyle = cor; c.lineWidth = 2; c.stroke()
                        c.lineTo(W, H); c.lineTo(W - (d.length - 1) * W / 59, H); c.closePath()
                        c.globalAlpha = 0.22; c.fillStyle = cor; c.fill()
                    }
                }
            }
        }
    }

    // ---------- processos ----------
    Rectangle {
        id: cab
        x: 14; y: graficos.y + graficos.height + 14
        width: parent.width - 28; height: 32
        color: "transparent"
        Row {
            anchors.fill: parent
            Repeater {
                model: [["Programa", "nome", cab.width - 260], ["Processador", "cpu", 130], ["Memória", "mem", 130]]
                delegate: Coluna {
                    required property var modelData
                    width: modelData[2]
                    texto: modelData[0]; ativa: t.ordem === modelData[1]
                    onClicado: t.ordem = modelData[1]
                }
            }
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.linha }
    }
    ListView {
        id: lista
        x: 14; y: cab.y + cab.height + 2
        width: parent.width - 28; height: rodape.y - y - 6
        clip: true
        model: t.ordenados
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: linha
            required property var modelData
            width: lista.width; height: 32
            radius: Tema.raio * 0.4
            readonly property bool sel: modelData.pid === t.escolhido
            color: sel ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, Tema.y2k ? 0.7 : 0.26) : pa.containsMouse ? Tema.hov : "transparent"
            Row {
                anchors.verticalCenter: parent.verticalCenter
                Text { width: lista.width - 260; leftPadding: 10; text: linha.modelData.nome; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; elide: Text.ElideRight }
                Text { width: 130; leftPadding: 10; text: linha.modelData.cpu.toFixed(1).replace(".", ",") + "%"; color: linha.modelData.cpu > 25 ? Tema.acc : Tema.ink; font.family: Tema.mono; font.pixelSize: 13 }
                Text { width: 130; leftPadding: 10; text: t.mb(linha.modelData.mem); color: Tema.ink; font.family: Tema.mono; font.pixelSize: 13 }
            }
            MouseArea { id: pa; anchors.fill: parent; hoverEnabled: true; onClicked: t.escolhido = linha.modelData.pid; onDoubleClicked: { t.escolhido = linha.modelData.pid } }
        }
    }

    Item {
        id: rodape
        x: 0; y: t.height - 54; width: t.width; height: 54
        Rectangle { width: parent.width; height: 1; color: Tema.linha }
        Text {
            x: 16; anchors.verticalCenter: parent.verticalCenter
            text: t.procs.length + " processos seus"
            color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Botao { texto: "Monitor completo"; implicitHeight: 36; border.width: 1; border.color: Tema.linha; onClicado: Estado.rodar(["sh", "-c", "flatpak run io.missioncenter.MissionCenter || plasma-systemmonitor"]) }
            Botao { texto: "Finalizar tarefa"; destaque: true; implicitHeight: 36; enabled: t.escolhido >= 0; opacity: enabled ? 1 : 0.45; onClicado: t.finalizar() }
        }
    }

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Delete) finalizar()
        else if (e.key === Qt.Key_Escape || ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_W)) fecharPedido()
        else return
        e.accepted = true
    }
}
