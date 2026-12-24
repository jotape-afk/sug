// Ícones da área de trabalho, iguais aos do protótipo: "Este computador", "Lixeira" e o que está na pasta
// Área de Trabalho de verdade. Clique seleciona (Ctrl soma, Shift pega o intervalo), arrastar no vazio faz
// o quadrado de seleção na cor do tema, duplo clique abre. Teclado: Enter, Del, F2, Ctrl+A e setas.
import QtQuick
import Qt.labs.folderlistmodel

FocusScope {
    id: mesa
    property real fundoBarra: Tema.barh + 22
    property bool mostrarIcones: true
    signal menuFundo(real x, real y)
    signal menuItem(real x, real y)
    signal fecharMenus()

    readonly property int celW: 96
    readonly property int celH: 100
    readonly property int folga: 4
    readonly property int margem: 14
    readonly property int linhas: Math.max(1, Math.floor((height - fundoBarra - margem * 2 + folga) / (celH + folga)))
    property var lista: []            // [{cam, nome, tipo, ext, cel: [coluna, linha]}]
    readonly property int colunas: Math.max(1, Math.floor((width - margem * 2 + folga) / (celW + folga)))
    readonly property int total: lista.length

    property var sel: ({})            // caminho -> true
    property int ancora: -1
    property string renomeando: ""
    property string renomearQuandoAparecer: ""

    FolderListModel {
        id: arquivos
        folder: Estado.pastaMesa ? "file://" + Estado.pastaMesa : ""
        showDirsFirst: true
        showHidden: false
        sortCaseSensitive: false
        nameFilters: []
    }
    function reler() {
        const L = [{ cam: "sug:pc", nome: "Este computador", tipo: "pc", ext: "" }, { cam: "sug:lixeira", nome: "Lixeira", tipo: "lixeira", ext: "" }]
        for (let k = 0; Estado.pastaMesa && k < arquivos.count; k++) {
            const dir = arquivos.get(k, "fileIsDir"), ext = dir ? "" : (arquivos.get(k, "fileSuffix") || "")
            L.push({ cam: arquivos.get(k, "filePath"), nome: arquivos.get(k, "fileName"), tipo: tipoDe(dir, ext), ext: ext })
        }
        posicionar(L)
        lista = L
        // tira da seleção o que sumiu
        const s = {}; let mudou = false
        for (const c in sel) { if (L.some(x => x.cam === c)) s[c] = true; else mudou = true }
        if (mudou) sel = s
        if (ancora >= L.length) ancora = L.length - 1
    }
    Timer { id: relerT; interval: 60; onTriggered: mesa.reler() }
    onLinhasChanged: relerT.restart()
    onColunasChanged: relerT.restart()

    // ---- lugar de cada ícone: quem foi arrastado fica onde soltou; o resto enche as vagas por coluna ----
    function chaveIcone(it) { return it.cam.indexOf("sug:") === 0 ? it.cam : it.nome }
    function posicionar(L) {
        const salvo = Estado.cfg.posIcones || {}, ocupado = {}
        const livre = (c, r) => !ocupado[c + "," + r]
        L.forEach(it => {
            const p = salvo[chaveIcone(it)]
            if (p && p[0] < colunas && p[1] < linhas && livre(p[0], p[1])) { it.cel = [p[0], p[1]]; ocupado[p[0] + "," + p[1]] = true }
        })
        let k = 0
        L.forEach(it => {
            if (it.cel) return
            while (!livre(Math.floor(k / linhas), k % linhas)) k++
            it.cel = [Math.floor(k / linhas), k % linhas]; ocupado[it.cel[0] + "," + it.cel[1]] = true
        })
    }
    function celulaEm(x, y) {
        return [Math.max(0, Math.min(colunas - 1, Math.round((x - margem - celW / 2) / (celW + folga)))),
                Math.max(0, Math.min(linhas - 1, Math.round((y - margem - celH / 2) / (celH + folga))))]
    }
    function itemNaCelula(c, r) { return lista.findIndex(it => it.cel && it.cel[0] === c && it.cel[1] === r) }

    // ---- arrastar ícones ----
    property bool arrastando: false
    property real arrDx: 0
    property real arrDy: 0
    property int alvoSolta: -1          // pasta ou lixeira embaixo do mouse
    function soltar(i, px, py) {
        const destino = alvoSolta
        arrastando = false; arrDx = 0; arrDy = 0; alvoSolta = -1
        const L = selecionados()
        if (destino >= 0) {
            const alvo = lista[destino], movidos = L.filter(c => c.indexOf("sug:") !== 0 && c !== alvo.cam)
            if (!movidos.length) return
            if (alvo.tipo === "lixeira") { paraLixeira(); return }
            if (alvo.tipo === "pasta") { Estado.rodar(["mv", "-n", "--"].concat(movidos).concat([alvo.cam + "/"])); selecionar([]); return }
            return
        }
        // muda de lugar: o ícone pego vai pra célula do mouse; os outros selecionados mantêm a distância
        const base = lista[i].cel, novo = celulaEm(px, py), dc = novo[0] - base[0], dr = novo[1] - base[1]
        if (!dc && !dr) return
        // guarda o lugar de todos, pra que os outros ícones não andem quando um sai do lugar
        const salvo = {}, ocupado = {}
        lista.forEach(it => { salvo[chaveIcone(it)] = [it.cel[0], it.cel[1]]; if (!sel[it.cam]) ocupado[it.cel[0] + "," + it.cel[1]] = true })
        lista.filter(it => sel[it.cam]).forEach(it => {
            let c = Math.max(0, Math.min(colunas - 1, it.cel[0] + dc)), r = Math.max(0, Math.min(linhas - 1, it.cel[1] + dr))
            // célula ocupada: procura a próxima vaga descendo pela coluna
            let n = 0
            while (ocupado[c + "," + r] && n++ < colunas * linhas) { r++; if (r >= linhas) { r = 0; c = (c + 1) % colunas } }
            ocupado[c + "," + r] = true
            salvo[chaveIcone(it)] = [c, r]
        })
        Estado.ajustar({ posIcones: salvo })
        reler()
    }
    Connections { target: Estado; function onCfgChanged() { relerT.restart() } }
    Connections {
        target: arquivos
        function onCountChanged() { relerT.restart() }
        function onStatusChanged() { relerT.restart() }
        function onRowsInserted() { relerT.restart() }
        function onRowsRemoved() { relerT.restart() }
        function onDataChanged() { relerT.restart() }
        function onModelReset() { relerT.restart() }
    }
    Component.onCompleted: reler()

    function caminho(i) { return lista[i] ? lista[i].cam : "" }
    function nome(i) { return lista[i] ? lista[i].nome : "" }
    function celula(i) {
        const c = lista[i] && lista[i].cel ? lista[i].cel : [Math.floor(i / linhas), i % linhas]
        return Qt.point(margem + c[0] * (celW + folga), margem + c[1] * (celH + folga))
    }
    function selecionados() { return Object.keys(sel) }
    function selecionar(lista, i) { const s = {}; lista.forEach(c => s[c] = true); sel = s; if (i !== undefined) ancora = i }
    function alternar(i) { const s = Object.assign({}, sel), c = caminho(i); if (s[c]) delete s[c]; else s[c] = true; sel = s; ancora = i }
    function intervalo(i) {
        const a = ancora < 0 ? i : ancora, L = []
        for (let k = Math.min(a, i); k <= Math.max(a, i); k++) L.push(caminho(k))
        const guardada = ancora; selecionar(L); ancora = guardada < 0 ? i : guardada
    }
    function todos() { const L = []; for (let k = 0; k < total; k++) L.push(caminho(k)); selecionar(L) }

    function abrir(c) {
        if (c === "sug:pc" || c === "sug:lixeira") { Estado.abrirExplorador(c); return }
        const it = lista.find(x => x.cam === c)
        Estado.abrirArquivo(c, it && it.tipo === "pasta")
    }
    function abrirSelecionados() { selecionados().slice(0, 6).forEach(abrir) }
    function paraLixeira() {
        const L = selecionados().filter(c => c.indexOf("sug:") !== 0)
        if (!L.length) return
        Estado.rodar(["sh", "-c", 'gio trash -- "$@" || kioclient move "$@" trash:/', "sug"].concat(L))
        Estado.som("lixeira")
        selecionar([])
    }
    function esvaziarLixeira() { Estado.rodar(["sh", "-c", 'gio trash --empty || kioclient exec trash:/']) }
    function renomear() {
        const L = selecionados()
        if (L.length === 1 && L[0].indexOf("sug:") !== 0) renomeando = L[0]
    }
    function confirmarNome(antigo, novo) {
        renomeando = ""
        novo = novo.trim().replace(/\//g, "")
        const dir = antigo.slice(0, antigo.lastIndexOf("/"))
        if (!novo || dir + "/" + novo === antigo) return
        Estado.rodar(["mv", "-n", "--", antigo, dir + "/" + novo])
        selecionar([dir + "/" + novo])
        mesa.forceActiveFocus()
    }
    function nomeLivre(base, ext) {
        const nomes = {}
        lista.forEach(x => nomes[x.nome] = true)
        let n = base + ext, k = 2
        while (nomes[n]) n = base + " " + (k++) + ext
        return n
    }
    function novaPasta() {
        if (!Estado.pastaMesa) return
        const c = Estado.pastaMesa + "/" + nomeLivre("Nova pasta", "")
        Estado.rodar(["mkdir", "-p", "--", c]); renomearQuandoAparecer = c; selecionar([c])
    }
    function novoTexto() {
        if (!Estado.pastaMesa) return
        const c = Estado.pastaMesa + "/" + nomeLivre("Novo texto", ".txt")
        Estado.rodar(["touch", "--", c]); renomearQuandoAparecer = c; selecionar([c])
    }
    function tipoDe(dir, ext) {
        if (dir) return "pasta"
        return ["png", "jpg", "jpeg", "webp", "gif", "bmp", "avif"].indexOf(ext.toLowerCase()) >= 0 ? "imagem" : "arquivo"
    }

    // ---------- fundo: clique limpa, botão direito abre o menu, arrastar faz o quadrado ----------
    MouseArea {
        id: fundoArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property point ini
        property bool arrastando: false
        property var antes: ({})
        onPressed: (m) => {
            mesa.forceActiveFocus()
            mesa.fecharMenus()
            if (mesa.renomeando) mesa.renomeando = ""
            if (m.button === Qt.RightButton) { mesa.selecionar([]); mesa.menuFundo(m.x, m.y); return }
            ini = Qt.point(m.x, m.y); arrastando = false
            antes = (m.modifiers & Qt.ControlModifier) ? Object.assign({}, mesa.sel) : ({})
            if (!(m.modifiers & Qt.ControlModifier)) mesa.selecionar([])
        }
        onPositionChanged: (m) => {
            if (!(m.buttons & Qt.LeftButton)) return
            if (!arrastando && Math.abs(m.x - ini.x) + Math.abs(m.y - ini.y) < 4) return
            arrastando = true
            const x1 = Math.min(ini.x, m.x), y1 = Math.min(ini.y, m.y), x2 = Math.max(ini.x, m.x), y2 = Math.max(ini.y, m.y)
            quadrado.x = x1; quadrado.y = y1; quadrado.width = x2 - x1; quadrado.height = y2 - y1
            const s = Object.assign({}, antes)
            for (let k = 0; mesa.mostrarIcones && k < mesa.total; k++) {
                const p = mesa.celula(k)
                if (p.x < x2 && p.x + mesa.celW > x1 && p.y < y2 && p.y + mesa.celH > y1) s[mesa.caminho(k)] = true
            }
            mesa.sel = s
        }
        onReleased: arrastando = false
    }

    // ---------- os ícones ----------
    Repeater {
        model: mesa.mostrarIcones ? mesa.lista : []
        delegate: Item {
            id: it
            required property int index
            required property var modelData
            readonly property string cam: modelData.cam
            readonly property bool fixo: index < 2
            readonly property bool dir: modelData.tipo === "pasta"
            readonly property string ext: modelData.ext
            readonly property bool marcado: mesa.sel[cam] === true
            readonly property point p: mesa.celula(index)
            readonly property bool movendo: mesa.arrastando && marcado
            x: p.x + (movendo ? mesa.arrDx : 0); y: p.y + (movendo ? mesa.arrDy : 0)
            z: movendo ? 5 : 0
            opacity: movendo ? 0.75 : 1
            Behavior on x { enabled: !it.movendo; NumberAnimation { duration: 200 * Tema.velocidade; easing.type: Easing.OutCubic } }
            Behavior on y { enabled: !it.movendo; NumberAnimation { duration: 200 * Tema.velocidade; easing.type: Easing.OutCubic } }
            width: mesa.celW; height: mesa.celH
            Component.onCompleted: if (cam === mesa.renomearQuandoAparecer) { mesa.renomearQuandoAparecer = ""; mesa.selecionar([cam], index); mesa.renomeando = cam }

            Rectangle {
                anchors.fill: parent
                radius: Tema.raio * 0.6
                color: mesa.alvoSolta === it.index ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.4) : it.marcado ? (Tema.y2k ? Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.7) : Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.26))
                                  : area.containsMouse ? Tema.hov : "transparent"
                border.width: 1
                border.color: it.marcado ? (Tema.y2k ? Qt.rgba(0, 0, 0, 0.25) : Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.5)) : "transparent"
                Behavior on color { ColorAnimation { duration: 90 } }
                Rectangle {   // brilho do Anos 2000
                    visible: Tema.y2k && it.marcado
                    x: 1; y: 1; width: parent.width - 2; height: parent.height / 2 - 1
                    radius: parent.radius - 1
                    gradient: Gradient { GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.55) } GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.08) } }
                }
            }
            IconeMesa {
                x: (parent.width - width) / 2; y: 8
                tipo: it.modelData.tipo
                ext: it.ext
                imagem: it.fixo ? "" : "file://" + encodeURI(it.cam)
            }
            Text {
                id: rotulo
                visible: mesa.renomeando !== it.cam
                x: 4; y: 61; width: parent.width - 8
                text: it.modelData.nome
                color: "white"
                style: Text.Raised; styleColor: Qt.rgba(0, 0, 0, 0.75)
                font.family: Tema.fonte; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                maximumLineCount: 2
                elide: Text.ElideRight
                lineHeight: 1.1
            }
            Rectangle {
                visible: mesa.renomeando === it.cam
                x: 3; y: 60; width: parent.width - 6; height: 22
                radius: 4
                color: Tema.pnl
                border.width: 1; border.color: Tema.acc
                TextInput {
                    id: campo
                    anchors.fill: parent; anchors.margins: 3
                    color: Tema.ink
                    font.family: Tema.fonte; font.pixelSize: 13
                    horizontalAlignment: TextInput.AlignHCenter
                    clip: true
                    selectByMouse: true
                    selectionColor: Tema.acc; selectedTextColor: Tema.onacc
                    property bool pronto: false
                    Keys.onReturnPressed: mesa.confirmarNome(it.cam, text)
                    Keys.onEnterPressed: mesa.confirmarNome(it.cam, text)
                    Keys.onEscapePressed: { mesa.renomeando = ""; mesa.forceActiveFocus() }
                    onActiveFocusChanged: if (!activeFocus && pronto && mesa.renomeando === it.cam) mesa.confirmarNome(it.cam, text)
                }
                onVisibleChanged: if (visible) {
                    const n = it.modelData.nome; campo.text = n
                    const ponto = n.lastIndexOf(".")
                    campo.forceActiveFocus(); campo.select(0, !it.dir && ponto > 0 ? ponto : n.length); campo.pronto = true
                } else campo.pronto = false
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                enabled: mesa.renomeando !== it.cam
                onPressed: (m) => {
                    mesa.forceActiveFocus(); mesa.fecharMenus()
                    if (mesa.renomeando) mesa.renomeando = ""
                    if (m.button === Qt.RightButton) {
                        if (!it.marcado) mesa.selecionar([it.cam], it.index)
                        const g = mapToItem(mesa, m.x, m.y); mesa.menuItem(g.x, g.y); return
                    }
                    ini = Qt.point(m.x, m.y); moveu = false; arrastou = false
                    if (m.modifiers & Qt.ControlModifier) mesa.alternar(it.index)
                    else if ((m.modifiers & Qt.ShiftModifier) && mesa.ancora >= 0) mesa.intervalo(it.index)
                    else if (!it.marcado) mesa.selecionar([it.cam], it.index)
                    else mesa.ancora = it.index
                }
                property point ini
                property bool moveu: false
                property bool arrastou: false
                onPositionChanged: (m) => {
                    if (!(m.buttons & Qt.LeftButton)) return
                    const g = mapToItem(mesa, m.x, m.y)
                    if (!moveu) {
                        if (Math.abs(m.x - ini.x) + Math.abs(m.y - ini.y) < 6) return
                        moveu = true; mesa.arrastando = true
                    }
                    const o = mapToItem(mesa, ini.x, ini.y)
                    mesa.arrDx = g.x - o.x; mesa.arrDy = g.y - o.y
                    // pasta ou lixeira embaixo do mouse (que não esteja sendo arrastada)
                    const c = mesa.celulaEm(g.x, g.y), k = mesa.itemNaCelula(c[0], c[1])
                    const q = k >= 0 ? mesa.lista[k] : null, p = k >= 0 ? mesa.celula(k) : null
                    const dentro = p && g.x >= p.x && g.x <= p.x + mesa.celW && g.y >= p.y && g.y <= p.y + mesa.celH
                    mesa.alvoSolta = dentro && q && !mesa.sel[q.cam] && (q.tipo === "pasta" || q.tipo === "lixeira") ? k : -1
                }
                onReleased: (m) => {
                    if (!moveu) return
                    moveu = false; arrastou = true
                    const g = mapToItem(mesa, m.x, m.y), o = mapToItem(mesa, ini.x, ini.y)
                    // a célula de destino é a do ícone pego, deslocado pelo arrasto
                    const p = mesa.celula(it.index)
                    mesa.soltar(it.index, p.x + mesa.celW / 2 + (g.x - o.x), p.y + mesa.celH / 2 + (g.y - o.y))
                }
                onClicked: (m) => { if (arrastou) { arrastou = false; return } if (m.button === Qt.LeftButton && !(m.modifiers & (Qt.ControlModifier | Qt.ShiftModifier))) mesa.selecionar([it.cam], it.index) }
                onDoubleClicked: (m) => { if (m.button === Qt.LeftButton) mesa.abrir(it.cam) }
            }
        }
    }

    // o quadrado de seleção, na cor do tema
    Rectangle {
        id: quadrado
        visible: fundoArea.arrastando
        color: Qt.rgba(Tema.acc.r, Tema.acc.g, Tema.acc.b, 0.22)
        border.width: 1; border.color: Tema.acc
        radius: 3
    }

    // teclado
    focus: true
    Keys.onPressed: (e) => {
        if (mesa.renomeando) return
        const ctrl = e.modifiers & Qt.ControlModifier
        const reais = selecionados().filter(c => c.indexOf("sug:") !== 0)
        if (ctrl && e.key === Qt.Key_A) todos()
        else if (ctrl && e.key === Qt.Key_C && reais.length) Estado.copiarArquivos(reais, false)
        else if (ctrl && e.key === Qt.Key_X && reais.length) Estado.copiarArquivos(reais, true)
        else if (ctrl && e.key === Qt.Key_V) Estado.colarArquivos(Estado.pastaMesa)
        else if (e.key === Qt.Key_Delete) paraLixeira()
        else if (e.key === Qt.Key_F2) renomear()
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) abrirSelecionados()
        else if (e.key === Qt.Key_Escape) selecionar([])
        else if ([Qt.Key_Up, Qt.Key_Down, Qt.Key_Left, Qt.Key_Right].indexOf(e.key) >= 0) {
            let i = ancora < 0 ? 0 : ancora
            if (ancora >= 0) {
                if (e.key === Qt.Key_Up) i -= 1
                else if (e.key === Qt.Key_Down) i += 1
                else if (e.key === Qt.Key_Left) i -= linhas
                else i += linhas
            }
            i = Math.max(0, Math.min(total - 1, i))
            selecionar([caminho(i)], i)
        }
        else return
        e.accepted = true
    }
}
