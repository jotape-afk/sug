// Explorador de arquivos do SUG, igual ao do protótipo: voltar/avançar/subir, caminho clicável e pesquisa
// em cima; barra de ações; favoritos, discos e lixeira na lateral; ícones ou detalhes no meio; prévia na
// direita. Pastas e arquivos usam a cor do tema.
import QtQuick
import Quickshell.Io
import Qt.labs.folderlistmodel

Item {
    id: ex
    property string pasta: Estado.casa          // caminho, "sug:pc" ou "sug:lixeira"
    property var hist: [pasta]
    property int hi: 0
    property string busca: ""
    property string vista: "grade"              // grade | detalhes
    property bool mostrarPrevia: true
    property string ordem: "nome"               // nome | data | tamanho | tipo
    property bool invertido: false
    property var sel: ({})
    property int ancora: -1
    property string renomeando: ""
    property string renomearQuandoAparecer: ""
    signal fecharPedido()

    readonly property string lixeiraPasta: Estado.casa + "/.local/share/Trash/files"
    readonly property bool naLixeira: pasta === "sug:lixeira"
    readonly property bool noPC: pasta === "sug:pc"
    readonly property string pastaReal: naLixeira ? lixeiraPasta : noPC ? "" : pasta
    readonly property string titulo: nomeDe(pasta) + " — Arquivos"

    function nomeDe(p) {
        if (p === "sug:pc") return "Este computador"
        if (p === "sug:lixeira") return "Lixeira"
        if (p === Estado.casa) return "Início"
        if (p === "/") return "Sistema"
        return p.split("/").pop()
    }
    function ir(p, novo) {
        if (!p) return
        if (novo !== false) { hist = hist.slice(0, hi + 1).concat([p]); hi = hist.length - 1 }
        pasta = p; busca = ""; campoBusca.text = ""; sel = {}; ancora = -1; renomeando = ""
        entra.restart()
        lista.forceActiveFocus()
    }
    function voltar() { if (hi > 0) { hi--; ir(hist[hi], false) } }
    function avancar() { if (hi < hist.length - 1) { hi++; ir(hist[hi], false) } }
    function subir() {
        if (noPC || naLixeira) return
        if (pasta === "/") { ir("sug:pc"); return }
        const p = pasta.slice(0, pasta.lastIndexOf("/")) || "/"
        ir(p)
    }

    // ---------- arquivos da pasta ----------
    FolderListModel {
        id: arquivos
        folder: ex.pastaReal ? "file://" + ex.pastaReal : ""
        showDirsFirst: true
        showHidden: false
        caseSensitive: false
        sortCaseSensitive: false
        sortField: ex.ordem === "data" ? FolderListModel.Time : ex.ordem === "tamanho" ? FolderListModel.Size : ex.ordem === "tipo" ? FolderListModel.Type : FolderListModel.Name
        sortReversed: ex.invertido
        nameFilters: ex.busca ? ["*" + ex.busca + "*"] : []
    }
    property var itens: []
    function reler() {
        const L = []
        for (let k = 0; ex.pastaReal && k < arquivos.count; k++) {
            const dir = arquivos.get(k, "fileIsDir"), ext = dir ? "" : (arquivos.get(k, "fileSuffix") || "")
            L.push({ cam: arquivos.get(k, "filePath"), nome: arquivos.get(k, "fileName"), dir: dir, ext: ext,
                     tipo: dir ? "pasta" : Estado.extImagem.indexOf(ext.toLowerCase()) >= 0 ? "imagem" : "arquivo",
                     tam: dir ? 0 : arquivos.get(k, "fileSize"), data: arquivos.get(k, "fileModified") })
        }
        itens = L
        const s = {}; for (const c in sel) if (L.some(x => x.cam === c)) s[c] = true
        sel = s
        const i = L.findIndex(x => x.cam === renomearQuandoAparecer)
        if (i >= 0) { renomearQuandoAparecer = ""; sel = ({ [L[i].cam]: true }); ancora = i; renomeando = L[i].cam }
    }
    Timer { id: relerT; interval: 50; onTriggered: ex.reler() }
    Connections {
        target: arquivos
        function onCountChanged() { relerT.restart() }
        function onStatusChanged() { relerT.restart() }
        function onRowsInserted() { relerT.restart() }
        function onRowsRemoved() { relerT.restart() }
        function onDataChanged() { relerT.restart() }
        function onModelReset() { relerT.restart() }
    }
    onPastaRealChanged: relerT.restart()

    // discos (pro "Este computador")
    property var discos: []
    Process {
        id: lerDiscos
        command: ["/usr/libexec/sug/discos"]
        stdout: StdioCollector { onStreamFinished: { const L = []; this.text.trim().split("\n").forEach(l => { try { L.push(JSON.parse(l)) } catch (x) {} }); ex.discos = L } }
    }
    onNoPCChanged: if (noPC) lerDiscos.running = true

    // ---------- seleção e ações ----------
    function selecionados() { return Object.keys(sel) }
    function itemDe(c) { return itens.find(x => x.cam === c) }
    function selecionar(L, i) { const s = {}; L.forEach(c => s[c] = true); sel = s; if (i !== undefined) ancora = i }
    function clicar(i, m) {
        const c = itens[i].cam
        if (m & Qt.ControlModifier) { const s = Object.assign({}, sel); if (s[c]) delete s[c]; else s[c] = true; sel = s; ancora = i }
        else if ((m & Qt.ShiftModifier) && ancora >= 0) { const L = []; for (let k = Math.min(ancora, i); k <= Math.max(ancora, i); k++) L.push(itens[k].cam); const a = ancora; selecionar(L); ancora = a }
        else selecionar([c], i)
    }
    function abrir(it) {
        if (!it) return
        if (it.dir) ir(it.cam)
        else Estado.abrirArquivo(it.cam, false)
    }
    function abrirSelecionados() { selecionados().slice(0, 6).forEach(c => abrir(itemDe(c))) }
    function nomeLivre(base, ext) {
        const n = {}; itens.forEach(x => n[x.nome] = true)
        let r = base + ext, k = 2
        while (n[r]) r = base + " " + (k++) + ext
        return r
    }
    function novaPasta() { if (!pastaReal || naLixeira) return; const c = pastaReal + "/" + nomeLivre("Nova pasta", ""); Estado.rodar(["mkdir", "-p", "--", c]); renomearQuandoAparecer = c }
    function novoTexto() { if (!pastaReal || naLixeira) return; const c = pastaReal + "/" + nomeLivre("Novo texto", ".txt"); Estado.rodar(["touch", "--", c]); renomearQuandoAparecer = c }
    function excluir() {
        const L = selecionados(); if (!L.length) return
        if (naLixeira) Estado.rodar(["sh", "-c", 'T="$HOME/.local/share/Trash"; for f in "$@"; do n=$(basename "$f"); rm -rf -- "$T/files/$n" "$T/info/$n.trashinfo"; done', "sug"].concat(L))
        else Estado.rodar(["sh", "-c", 'gio trash -- "$@" || kioclient move "$@" trash:/', "sug"].concat(L))
        Estado.som("lixeira"); sel = {}
    }
    function restaurar() {
        const L = selecionados(); if (!L.length) return
        Estado.rodar(["sh", "-c", 'for f in "$@"; do gio trash --restore "trash:///$(basename "$f")"; done', "sug"].concat(L)); sel = {}
    }
    function esvaziar() { Estado.rodar(["sh", "-c", 'gio trash --empty || rm -rf "$HOME/.local/share/Trash/files/"* "$HOME/.local/share/Trash/info/"*']); Estado.som("lixeira") }
    function confirmarNome(antigo, novo) {
        renomeando = ""
        novo = novo.trim().replace(/\//g, "")
        const dir = antigo.slice(0, antigo.lastIndexOf("/"))
        if (!novo || dir + "/" + novo === antigo) { lista.forceActiveFocus(); return }
        Estado.rodar(["mv", "-n", "--", antigo, dir + "/" + novo])
        selecionar([dir + "/" + novo]); lista.forceActiveFocus()
    }
    function tamanho(b) {
        if (b < 1024) return b + " B"
        const u = ["KB", "MB", "GB", "TB"]; let i = -1
        do { b /= 1024; i++ } while (b >= 1024 && i < u.length - 1)
        return (b < 10 ? b.toFixed(1) : Math.round(b)).toString().replace(".", ",") + " " + u[i]
    }
    function tipoTexto(it) {
        if (!it) return ""
        if (it.dir) return "Pasta"
        if (it.tipo === "imagem") return "Imagem " + it.ext.toUpperCase()
        return it.ext ? "Arquivo " + it.ext.toUpperCase() : "Arquivo"
    }
    function quando(d) { return d ? Qt.formatDateTime(d, "dd/MM/yyyy hh:mm") : "" }

    // ---------- visual ----------
    Rectangle { anchors.fill: parent; color: Tema.vidro(Tema.solido ? 1 : Estado.desfoqueReal ? Math.max(Tema.pa, 0.82) : 0.95) }

    // navegação
    Item {
        id: nav
        x: 8; y: 6; width: parent.width - 16; height: 40
        Row {
            id: setas
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Botao { glifo: "back"; implicitWidth: 34; implicitHeight: 34; enabled: ex.hi > 0; opacity: enabled ? 1 : 0.35; onClicado: ex.voltar() }
            Botao { glifo: "fwd"; implicitWidth: 34; implicitHeight: 34; enabled: ex.hi < ex.hist.length - 1; opacity: enabled ? 1 : 0.35; onClicado: ex.avancar() }
            Botao { glifo: "up"; implicitWidth: 34; implicitHeight: 34; enabled: !ex.noPC && !ex.naLixeira; opacity: enabled ? 1 : 0.35; onClicado: ex.subir() }
        }
        Rectangle {
            id: caminho
            anchors { left: setas.right; leftMargin: 8; right: caixaBusca.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            height: 34; radius: Tema.raio * 0.55
            color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.06)
            border.width: 1; border.color: Tema.linha
            clip: true
            readonly property var partes: {
                if (ex.noPC || ex.naLixeira) return [[ex.nomeDe(ex.pasta), ex.pasta]]
                const p = ex.pasta, L = []
                if (p.indexOf(Estado.casa) === 0) {
                    L.push(["Início", Estado.casa])
                    let acc = Estado.casa
                    p.slice(Estado.casa.length).split("/").filter(x => x).forEach(x => { acc += "/" + x; L.push([x, acc]) })
                } else {
                    L.push(["Este computador", "sug:pc"]); L.push(["Sistema", "/"])
                    let acc = ""
                    p.split("/").filter(x => x).forEach(x => { acc += "/" + x; L.push([x, acc]) })
                }
                return L
            }
            Row {
                x: 4; anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                Repeater {
                    model: caminho.partes
                    delegate: Row {
                        required property var modelData
                        required property int index
                        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                        Glifo { visible: index > 0; nome: "fwd"; width: 12; height: 12; cor: Tema.mut; anchors.verticalCenter: parent.verticalCenter }
                        Botao { texto: modelData[0]; implicitHeight: 28; onClicado: ex.ir(modelData[1]) }
                    }
                }
            }
        }
        Rectangle {
            id: caixaBusca
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: 220; height: 34; radius: Tema.raio * 0.55
            color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.06)
            border.width: 1; border.color: campoBusca.activeFocus ? Tema.acc : Tema.linha
            Glifo { x: 10; nome: "search"; width: 16; height: 16; cor: Tema.mut; anchors.verticalCenter: parent.verticalCenter }
            TextInput {
                id: campoBusca
                anchors { left: parent.left; leftMargin: 34; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13
                selectionColor: Tema.acc; selectedTextColor: Tema.onacc
                clip: true
                onTextChanged: ex.busca = text.trim()
                Keys.onEscapePressed: { text = ""; lista.forceActiveFocus() }
                Text { visible: !campoBusca.text; text: "Pesquisar"; color: Tema.mut; font: campoBusca.font; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }

    // barra de ações
    Row {
        id: acoes
        x: 8; y: nav.y + nav.height + 4
        height: 36
        spacing: 2
        readonly property int n: ex.selecionados().length
        Repeater {
            model: ex.naLixeira ? [
                ["Restaurar", "undo", () => ex.restaurar(), acoes.n > 0],
                ["Excluir de vez", "del", () => ex.excluir(), acoes.n > 0],
                ["Esvaziar lixeira", "del", () => ex.esvaziar(), ex.itens.length > 0]
            ] : [
                ["Nova pasta", "plus", () => ex.novaPasta(), !ex.noPC],
                ["Recortar", "cut", () => Estado.copiarArquivos(ex.selecionados(), true), acoes.n > 0],
                ["Copiar", "copy", () => Estado.copiarArquivos(ex.selecionados(), false), acoes.n > 0],
                ["Colar", "paste", () => Estado.colarArquivos(ex.pastaReal), Estado.arqClip.cams.length > 0 && !ex.noPC],
                ["Renomear", "ren", () => ex.renomeando = ex.selecionados()[0], acoes.n === 1],
                ["Excluir", "del", () => ex.excluir(), acoes.n > 0],
                ["Classificar: " + ({ nome: "nome", data: "data", tamanho: "tamanho", tipo: "tipo" })[ex.ordem], "sort", () => { const L = ["nome", "data", "tamanho", "tipo"]; ex.ordem = L[(L.indexOf(ex.ordem) + 1) % L.length] }, !ex.noPC]
            ]
            delegate: Botao {
                required property var modelData
                glifo: modelData[1]; texto: modelData[0]; tamGlifo: 16
                implicitHeight: 34
                enabled: modelData[3]
                opacity: enabled ? 1 : 0.4
                onClicado: modelData[2]()
            }
        }
    }
    Rectangle { x: 0; y: acoes.y + acoes.height + 4; width: parent.width; height: 1; color: Tema.linha }

    // lateral
    Flickable {
        id: lateral
        x: 0; y: acoes.y + acoes.height + 5
        width: ex.width < 620 ? 0 : 196; height: rodape.y - y
        visible: width > 0
        contentHeight: colLateral.height + 16
        clip: true
        Column {
            id: colLateral
            x: 8; y: 8; width: parent.width - 16
            spacing: 1
            Repeater {
                model: {
                    const X = Estado.pastasXdg, casa = Estado.casa
                    const f = (k, nome, glifo) => X[k] && X[k] !== casa ? [[nome, X[k], glifo]] : []
                    return [["Início", casa, "open"], ["h", "Favoritos"]]
                        .concat(f("DESKTOP", "Área de trabalho", "desk")).concat(f("DOCUMENTS", "Documentos", "clip"))
                        .concat(f("DOWNLOAD", "Downloads", "down")).concat(f("PICTURES", "Imagens", "img"))
                        .concat(f("MUSIC", "Músicas", "note")).concat(f("VIDEOS", "Vídeos", "play"))
                        .concat([["hr"], ["Este computador", "sug:pc", "desk"]])
                        .concat(ex.discos.filter(d => d.pasta !== casa).map(d => [d.nome, d.pasta, "tab"]))
                        .concat([["hr"], ["Lixeira", "sug:lixeira", "del"]])
                }
                delegate: Item {
                    required property var modelData
                    width: colLateral.width
                    height: modelData[0] === "hr" ? 15 : modelData[0] === "h" ? 30 : 34
                    Rectangle { visible: modelData[0] === "hr"; anchors.centerIn: parent; width: parent.width - 8; height: 1; color: Tema.linha }
                    Text { visible: modelData[0] === "h"; x: 9; anchors.bottom: parent.bottom; anchors.bottomMargin: 6; text: modelData[1] || ""; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Rectangle {
                        visible: modelData[0] !== "hr" && modelData[0] !== "h"
                        anchors.fill: parent
                        radius: Tema.raio * 0.5
                        color: ex.pasta === modelData[1] ? Tema.sel : la.containsMouse ? Tema.hov : "transparent"
                        Row {
                            x: 9; anchors.verticalCenter: parent.verticalCenter
                            spacing: 10
                            Glifo { nome: modelData[2] || "open"; width: 18; height: 18; anchors.verticalCenter: parent.verticalCenter; cor: ex.pasta === modelData[1] ? Tema.acc : Tema.ink }
                            Text { text: modelData[0]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; width: colLateral.width - 46 }
                        }
                        MouseArea { id: la; anchors.fill: parent; hoverEnabled: true; onClicked: ex.ir(modelData[1]) }
                    }
                }
            }
        }
    }
    Rectangle { visible: lateral.visible; x: lateral.width; y: lateral.y; width: 1; height: lateral.height; color: Tema.linha }

    // ---------- lista ----------
    FocusScope {
        id: lista
        focus: true
        x: lateral.width + 1; y: lateral.y
        width: (previa.visible ? previa.x : ex.width) - x; height: lateral.height
        clip: true
        NumberAnimation on opacity { id: entra; from: 0; to: 1; duration: 200 * Tema.velocidade; easing.type: Easing.OutCubic }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onPressed: { lista.forceActiveFocus(); ex.sel = {}; ex.renomeando = "" }
        }
        // "Este computador": pastas e discos
        Flickable {
            anchors.fill: parent
            visible: ex.noPC
            contentHeight: colPC.height + 30
            Column {
                id: colPC
                x: 18; y: 14; width: parent.width - 36
                spacing: 10
                Text { text: "Pastas"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold }
                Flow {
                    width: parent.width; spacing: 4
                    Repeater {
                        model: ["DESKTOP", "DOCUMENTS", "DOWNLOAD", "PICTURES", "MUSIC", "VIDEOS"].map(k => Estado.pastasXdg[k]).filter(p => p && p !== Estado.casa)
                        delegate: Rectangle {
                            required property var modelData
                            width: 96; height: 100; radius: Tema.raio * 0.6
                            color: pp.containsMouse ? Tema.hov : "transparent"
                            IconeMesa { tipo: "pasta"; x: 22; y: 8 }
                            Text { x: 4; y: 61; width: 88; text: modelData.split("/").pop(); color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
                            MouseArea { id: pp; anchors.fill: parent; hoverEnabled: true; onDoubleClicked: ex.ir(modelData) }
                        }
                    }
                }
                Text { text: "Discos"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold }
                Flow {
                    width: parent.width; spacing: 10
                    Repeater {
                        model: ex.discos
                        delegate: Rectangle {
                            required property var modelData
                            width: 280; height: 74; radius: Tema.raio * 0.7
                            color: dd.containsMouse ? Tema.hov : Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.05)
                            border.width: 1; border.color: Tema.linha
                            Glifo { x: 14; y: 14; nome: "tab"; width: 30; height: 30; cor: Tema.acc }
                            Column {
                                x: 56; y: 12; width: parent.width - 70; spacing: 5
                                Text { text: modelData.nome; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.Medium }
                                Rectangle {
                                    width: parent.width; height: 6; radius: 3; color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.12)
                                    Rectangle { width: parent.width * Math.min(1, modelData.usado / Math.max(1, modelData.total)); height: parent.height; radius: 3; color: Tema.acc }
                                }
                                Text { text: ex.tamanho(modelData.total - modelData.usado) + " livres de " + ex.tamanho(modelData.total); color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12 }
                            }
                            MouseArea { id: dd; anchors.fill: parent; hoverEnabled: true; onDoubleClicked: ex.ir(modelData.pasta) }
                        }
                    }
                }
            }
        }
        // vazio
        Text {
            visible: !ex.noPC && ex.itens.length === 0 && arquivos.status === FolderListModel.Ready
            anchors.centerIn: parent
            text: ex.naLixeira ? "A lixeira está vazia." : ex.busca ? "Nada encontrado com esse nome." : "Esta pasta está vazia."
            color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 14
        }
        // ícones
        GridView {
            id: grade
            anchors.fill: parent; anchors.margins: 10
            visible: !ex.noPC && ex.vista === "grade"
            cellWidth: 100; cellHeight: 104
            model: visible ? ex.itens : []
            boundsBehavior: Flickable.StopAtBounds
            delegate: Item {
                id: gi
                required property var modelData
                required property int index
                readonly property bool marcado: ex.sel[modelData.cam] === true
                width: 96; height: 100
                Rectangle {
                    anchors.fill: parent; radius: Tema.raio * 0.6
                    color: gi.marcado ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, Tema.y2k ? 0.7 : 0.26) : ga.containsMouse ? Tema.hov : "transparent"
                    border.width: 1; border.color: gi.marcado ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.5) : "transparent"
                }
                IconeMesa { x: 22; y: 8; tipo: gi.modelData.tipo; ext: gi.modelData.ext; imagem: "file://" + encodeURI(gi.modelData.cam) }
                Text {
                    visible: ex.renomeando !== gi.modelData.cam
                    x: 4; y: 61; width: 88
                    text: gi.modelData.nome; color: Tema.ink
                    font.family: Tema.fonte; font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere; maximumLineCount: 2; elide: Text.ElideRight
                }
                CampoNome { visible: ex.renomeando === gi.modelData.cam; x: 3; y: 60; width: 90; nome: gi.modelData.nome; ehPasta: gi.modelData.dir; onPronto: (t) => ex.confirmarNome(gi.modelData.cam, t); onCancelou: { ex.renomeando = ""; lista.forceActiveFocus() } }
                MouseArea {
                    id: ga
                    anchors.fill: parent; hoverEnabled: true
                    enabled: ex.renomeando !== gi.modelData.cam
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onPressed: (m) => { lista.forceActiveFocus(); if (!gi.marcado || m.button === Qt.LeftButton) ex.clicar(gi.index, m.button === Qt.LeftButton ? m.modifiers : 0); if (m.button === Qt.RightButton) ex.menuEm(mapToItem(ex, m.x, m.y)) }
                    onDoubleClicked: ex.abrir(gi.modelData)
                }
            }
        }
        // detalhes
        ListView {
            id: detalhes
            anchors.fill: parent; anchors.margins: 6
            visible: !ex.noPC && ex.vista === "detalhes"
            model: visible ? ex.itens : []
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            readonly property real cNome: width - 400
            header: Row {
                height: 32
                Repeater {
                    model: [["Nome", "nome", detalhes.cNome], ["Modificado", "data", 160], ["Tipo", "tipo", 130], ["Tamanho", "tamanho", 100]]
                    delegate: Coluna {
                        required property var modelData
                        width: modelData[2]
                        texto: modelData[0]; ativa: ex.ordem === modelData[1]; seta: ex.invertido ? "↓" : "↑"
                        onClicado: { if (ex.ordem === modelData[1]) ex.invertido = !ex.invertido; else { ex.ordem = modelData[1]; ex.invertido = false } }
                    }
                }
            }
            delegate: Rectangle {
                id: li
                required property var modelData
                required property int index
                readonly property bool marcado: ex.sel[modelData.cam] === true
                width: detalhes.width; height: 34; radius: Tema.raio * 0.45
                color: marcado ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, Tema.y2k ? 0.7 : 0.26) : lia.containsMouse ? Tema.hov : "transparent"
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    Item {
                        width: detalhes.cNome; height: 34
                        IconeMesa { scale: 0.48; x: -10; y: -7; tipo: li.modelData.tipo; ext: li.modelData.ext; imagem: "file://" + encodeURI(li.modelData.cam) }
                        Text { visible: ex.renomeando !== li.modelData.cam; x: 38; width: parent.width - 44; anchors.verticalCenter: parent.verticalCenter; text: li.modelData.nome; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; elide: Text.ElideRight }
                        CampoNome { visible: ex.renomeando === li.modelData.cam; x: 36; width: parent.width - 44; anchors.verticalCenter: parent.verticalCenter; alinharCentro: false; nome: li.modelData.nome; ehPasta: li.modelData.dir; onPronto: (t) => ex.confirmarNome(li.modelData.cam, t); onCancelou: { ex.renomeando = ""; lista.forceActiveFocus() } }
                    }
                    Text { width: 160; text: ex.quando(li.modelData.data); color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                    Text { width: 130; text: ex.tipoTexto(li.modelData); color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter }
                    Text { width: 100; text: li.modelData.dir ? "" : ex.tamanho(li.modelData.tam); color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea {
                    id: lia
                    anchors.fill: parent; hoverEnabled: true
                    enabled: ex.renomeando !== li.modelData.cam
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onPressed: (m) => { lista.forceActiveFocus(); if (!li.marcado || m.button === Qt.LeftButton) ex.clicar(li.index, m.button === Qt.LeftButton ? m.modifiers : 0); if (m.button === Qt.RightButton) ex.menuEm(mapToItem(ex, m.x, m.y)) }
                    onDoubleClicked: ex.abrir(li.modelData)
                }
            }
        }
        Keys.onPressed: (e) => {
            if (ex.renomeando) return
            const c = e.modifiers & Qt.ControlModifier, a = e.modifiers & Qt.AltModifier, n = ex.itens.length
            if (e.key === Qt.Key_Backspace || (a && e.key === Qt.Key_Left)) ex.voltar()
            else if (a && e.key === Qt.Key_Right) ex.avancar()
            else if (a && e.key === Qt.Key_Up) ex.subir()
            else if (c && e.key === Qt.Key_A) ex.selecionar(ex.itens.map(x => x.cam))
            else if (c && e.key === Qt.Key_C && ex.selecionados().length) Estado.copiarArquivos(ex.selecionados(), false)
            else if (c && e.key === Qt.Key_X && ex.selecionados().length && !ex.naLixeira) Estado.copiarArquivos(ex.selecionados(), true)
            else if (c && e.key === Qt.Key_V && !ex.noPC && !ex.naLixeira) Estado.colarArquivos(ex.pastaReal)
            else if (c && e.key === Qt.Key_F) campoBusca.forceActiveFocus()
            else if (c && e.key === Qt.Key_N) Estado.abrirExplorador(ex.pastaReal || Estado.casa)
            else if (c && e.key === Qt.Key_W) ex.fecharPedido()
            else if (e.key === Qt.Key_Delete) ex.excluir()
            else if (e.key === Qt.Key_F2 && ex.selecionados().length === 1) ex.renomeando = ex.selecionados()[0]
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) ex.abrirSelecionados()
            else if (e.key === Qt.Key_Escape) ex.sel = {}
            else if (n && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].indexOf(e.key) >= 0) {
                const col = ex.vista === "grade" ? Math.max(1, Math.floor(grade.width / grade.cellWidth)) : 1
                let i = ex.ancora < 0 ? 0 : ex.ancora
                if (ex.ancora >= 0) {
                    if (e.key === Qt.Key_Left) i -= ex.vista === "grade" ? 1 : 0
                    else if (e.key === Qt.Key_Right) i += ex.vista === "grade" ? 1 : 0
                    else if (e.key === Qt.Key_Up) i -= col
                    else i += col
                }
                i = Math.max(0, Math.min(n - 1, i))
                ex.selecionar([ex.itens[i].cam], i)
                if (ex.vista === "grade") grade.positionViewAtIndex(i, GridView.Contain); else detalhes.positionViewAtIndex(i, ListView.Contain)
            }
            else return
            e.accepted = true
        }
    }

    // ---------- prévia ----------
    Item {
        id: previa
        visible: ex.mostrarPrevia && ex.width >= 860
        x: ex.width - 232; y: lateral.y; width: 232; height: lateral.height
        Rectangle { width: 1; height: parent.height; color: Tema.linha }
        readonly property var it: { const L = ex.selecionados(); return L.length === 1 ? ex.itemDe(L[0]) : null }
        readonly property int varios: ex.selecionados().length
        Column {
            x: 16; y: 18; width: parent.width - 32
            spacing: 8
            Item {
                width: parent.width; height: 120
                Image {
                    id: grande
                    anchors.centerIn: parent
                    visible: previa.it && previa.it.tipo === "imagem" && status === Image.Ready
                    source: previa.it && previa.it.tipo === "imagem" ? "file://" + encodeURI(previa.it.cam) : ""
                    asynchronous: true
                    sourceSize: Qt.size(400, 240)
                    width: Math.min(parent.width, 200); height: 120
                    fillMode: Image.PreserveAspectFit
                }
                IconeMesa {
                    visible: !grande.visible
                    anchors.centerIn: parent
                    scale: 1.8
                    tipo: previa.varios > 1 || !previa.it ? "pasta" : previa.it.tipo === "imagem" ? "arquivo" : previa.it.tipo
                    ext: previa.it ? previa.it.ext : ""
                }
            }
            Text {
                width: parent.width
                text: previa.varios > 1 ? previa.varios + " itens selecionados" : previa.it ? previa.it.nome : ex.nomeDe(ex.pasta)
                color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 15; font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere; maximumLineCount: 3; elide: Text.ElideRight
            }
            Text {
                width: parent.width
                visible: previa.varios <= 1
                text: previa.it ? ex.tipoTexto(previa.it) : ex.itens.length + (ex.itens.length === 1 ? " item" : " itens")
                color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
            }
            Item { width: 1; height: 6 }
            Repeater {
                model: previa.it ? [["Tamanho", previa.it.dir ? "—" : ex.tamanho(previa.it.tam)], ["Modificado", ex.quando(previa.it.data)], ["Local", previa.it.cam.slice(0, previa.it.cam.lastIndexOf("/")).replace(Estado.casa, "Início")]] : []
                delegate: Column {
                    required property var modelData
                    width: parent.width
                    Text { text: modelData[0]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12 }
                    Text { width: parent.width; text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; wrapMode: Text.WrapAnywhere }
                }
            }
            Botao { visible: !!previa.it; texto: "Abrir"; destaque: true; implicitHeight: 34; onClicado: ex.abrir(previa.it) }
        }
    }

    // ---------- rodapé ----------
    Item {
        id: rodape
        x: 0; y: ex.height - 32; width: ex.width; height: 32
        Rectangle { width: parent.width; height: 1; color: Tema.linha }
        Text {
            x: 14; anchors.verticalCenter: parent.verticalCenter
            readonly property int n: ex.selecionados().length
            text: ex.noPC ? ex.discos.length + (ex.discos.length === 1 ? " disco" : " discos") : ex.itens.length + (ex.itens.length === 1 ? " item" : " itens") + (n ? ", " + n + " selecionado" + (n > 1 ? "s" : "") : "")
            color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Botao { glifo: "eye"; tamGlifo: 15; implicitWidth: 28; implicitHeight: 26; ligado: ex.mostrarPrevia; onClicado: ex.mostrarPrevia = !ex.mostrarPrevia }
            Botao { glifo: "grid"; tamGlifo: 15; implicitWidth: 28; implicitHeight: 26; ligado: ex.vista === "grade"; onClicado: ex.vista = "grade" }
            Botao { glifo: "list"; tamGlifo: 15; implicitWidth: 28; implicitHeight: 26; ligado: ex.vista === "detalhes"; onClicado: ex.vista = "detalhes" }
        }
    }

    // ---------- botão direito ----------
    function menuEm(p) {
        menu.x = Math.min(p.x, ex.width - menu.width - 6); menu.y = Math.min(p.y, ex.height - menu.height - 6); menu.visible = true
    }
    MouseArea {
        anchors.fill: parent
        visible: menu.visible
        z: 9
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: menu.visible = false
    }
    MenuMesa {
        id: menu
        z: 10
        visible: false
        tw: ex.width; th: ex.height
        readonly property int n: ex.selecionados().length
        readonly property var um: n === 1 ? ex.itemDe(ex.selecionados()[0]) : null
        itens: ex.naLixeira ? [
            ["Restaurar", "undo", () => ex.restaurar()],
            ["Excluir de vez", "del", () => ex.excluir()]
        ] : [
            ["Abrir", "open", () => ex.abrirSelecionados()],
            ...(menu.um && menu.um.dir ? [["Abrir em nova janela", "plus", () => Estado.abrirExplorador(menu.um.cam)]] : []),
            ...(menu.um && menu.um.tipo === "imagem" ? [["Usar como wallpaper", "img", () => Estado.usarComoWallpaper(menu.um.cam)]] : []),
            ["Recortar", "cut", () => Estado.copiarArquivos(ex.selecionados(), true)],
            ["Copiar", "copy", () => Estado.copiarArquivos(ex.selecionados(), false)],
            ["Renomear", "ren", () => ex.renomeando = ex.selecionados()[0], n === 1],
            ["Mover pra lixeira", "del", () => ex.excluir()]
        ]
    }
    // botão direito no vazio
    MouseArea {
        x: lista.x; y: lista.y; width: lista.width; height: lista.height
        z: -1
        acceptedButtons: Qt.RightButton
        onPressed: (m) => { ex.sel = {}; menuVazio.x = Math.min(m.x + x, ex.width - menuVazio.width - 6); menuVazio.y = Math.min(m.y + y, ex.height - menuVazio.height - 6); menuVazio.visible = !ex.noPC }
    }
    MouseArea { anchors.fill: parent; visible: menuVazio.visible; z: 9; acceptedButtons: Qt.LeftButton | Qt.RightButton; onPressed: menuVazio.visible = false }
    MenuMesa {
        id: menuVazio
        z: 10; visible: false
        tw: ex.width; th: ex.height
        itens: ex.naLixeira ? [["Esvaziar lixeira", "del", () => ex.esvaziar(), ex.itens.length > 0]] : [
            ["Nova pasta", "plus", () => ex.novaPasta()],
            ["Novo texto", "ren", () => ex.novoTexto()],
            ["Colar", "paste", () => Estado.colarArquivos(ex.pastaReal), Estado.arqClip.cams.length > 0],
            ["Ícones", "grid", () => ex.vista = "grade"],
            ["Detalhes", "list", () => ex.vista = "detalhes"],
            ["Abrir o terminal aqui", "list", () => Estado.rodar(["konsole", "--workdir", ex.pastaReal])]
        ]
    }
}
