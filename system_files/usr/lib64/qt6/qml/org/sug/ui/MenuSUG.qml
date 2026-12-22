// Menu iniciar do SUG: busca, grade de aplicativos, recentes e rodapé (igual ao protótipo).
// Só a parte visual. Quem usa passa as listas e trata os sinais.
import QtQuick
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami

FocusScope {
    id: m
    // [{nome, icone, id, extra}] — extra = palavras pra busca (nome genérico, palavras-chave)
    property var apps: []
    property var fixados: []          // ids que aparecem na grade, em ordem
    property var recentes: []         // [{nome, icone, sub, url}]
    property var ajustes: []          // [{nome, alvo}]
    property string usuario: "ujotape"
    property url avatar: ""
    signal abrirApp(var app)
    signal abrirRecente(var item)
    signal abrirAjuste(var item)
    signal buscarTudo(string texto)
    signal botaoAjustes()
    signal botaoWindows()
    signal botaoBloquear()
    signal botaoEnergia()

    implicitWidth: 560
    implicitHeight: 600

    readonly property var grade: {
        const porId = {}
        apps.forEach(a => porId[a.id] = a)
        const g = fixados.map(i => porId[i]).filter(a => a)
        return g.length ? g : apps.slice(0, 18)
    }
    property var resultados: []
    property int sel: 0

    function limpa(s) { return String(s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function buscar() {
        const q = limpa(campo.text.trim())
        if (!q) { resultados = []; return }
        const r = []
        apps.forEach(a => {
            const n = limpa(a.nome)
            const p = n.startsWith(q) ? 0 : n.split(/\s+/).some(w => w.startsWith(q)) ? 1 : (n.includes(q) || limpa(a.extra).includes(q)) ? 2 : -1
            if (p >= 0) r.push({ p: p, nome: a.nome, icone: a.icone, sub: "Aplicativo", tipo: "app", obj: a })
        })
        ajustes.forEach(s => { if (limpa(s.nome).includes(q)) r.push({ p: 3, nome: s.nome, icone: "configure", sub: "Ajustes", tipo: "ajuste", obj: s }) })
        recentes.forEach(f => { if (limpa(f.nome).includes(q)) r.push({ p: 4, nome: f.nome, icone: f.icone, sub: f.sub, tipo: "recente", obj: f }) })
        r.sort((a, b) => a.p - b.p)
        r.length = Math.min(r.length, 14)
        r.push({ p: 9, nome: "Pesquisar “" + campo.text.trim() + "” em tudo", icone: "search", sub: "Arquivos, contas, cálculos e mais", tipo: "tudo", obj: campo.text.trim() })
        resultados = r
        sel = 0
    }
    function ativar(r) {
        if (r.tipo === "app") abrirApp(r.obj)
        else if (r.tipo === "ajuste") abrirAjuste(r.obj)
        else if (r.tipo === "recente") abrirRecente(r.obj)
        else buscarTudo(r.obj)
    }
    function textoTeste(t) { campo.text = t }
    function limpar() { campo.text = ""; resultados = []; campo.forceActiveFocus() }

    Keys.forwardTo: [campo]

    Column {
        id: col
        anchors.fill: parent
        anchors.margins: 18
        anchors.bottomMargin: 0
        spacing: 14

        // campo de busca
        Rectangle {
            id: caixa
            width: parent.width
            height: 42
            radius: 9
            color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            border.color: campo.activeFocus ? Kirigami.Theme.highlightColor : Qt.rgba(1, 1, 1, 0.12)
            Behavior on border.color { ColorAnimation { duration: 150 } }
            Kirigami.Icon { id: lupa; source: "search"; width: 18; height: 18; anchors.left: parent.left; anchors.leftMargin: 13; anchors.verticalCenter: parent.verticalCenter; color: Kirigami.Theme.disabledTextColor }
            TextInput {
                id: campo
                anchors { left: lupa.right; right: parent.right; leftMargin: 9; rightMargin: 13; verticalCenter: parent.verticalCenter }
                focus: true
                color: Kirigami.Theme.textColor
                selectionColor: Kirigami.Theme.highlightColor
                selectedTextColor: Kirigami.Theme.highlightedTextColor
                font.pixelSize: 16
                clip: true
                onTextChanged: m.buscar()
                Keys.onPressed: (e) => {
                    const n = m.resultados.length
                    if (!n) return
                    if (e.key === Qt.Key_Down) { m.sel = (m.sel + 1) % n; e.accepted = true }
                    else if (e.key === Qt.Key_Up) { m.sel = (m.sel - 1 + n) % n; e.accepted = true }
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { m.ativar(m.resultados[m.sel]); e.accepted = true }
                }
                Text { visible: !campo.text; text: "Pesquisar aplicativos, arquivos e ajustes"; color: Kirigami.Theme.disabledTextColor; font: campo.font; anchors.verticalCenter: parent.verticalCenter }
            }
        }

        // área que rola
        Flickable {
            id: rolo
            width: parent.width
            height: parent.height - caixa.height - rodape.height - col.spacing * 2
            contentHeight: m.resultados.length ? lista.height : inicio.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            QQC.ScrollBar.vertical: QQC.ScrollBar { policy: QQC.ScrollBar.AsNeeded }

            // início: aplicativos + recentes
            Column {
                id: inicio
                width: parent.width
                spacing: 14
                visible: !m.resultados.length
                opacity: visible ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 160 } }
                Text { text: "Aplicativos"; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13; font.weight: Font.DemiBold }
                Grid {
                    id: grade
                    width: parent.width
                    columns: Math.max(1, Math.floor(width / 88))
                    readonly property real cw: width / columns
                    Repeater {
                        model: m.grade
                        delegate: Rectangle {
                            width: grade.cw; height: 86; radius: 8
                            color: ma.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }
                            scale: ma.pressed ? 0.94 : 1
                            Behavior on scale { NumberAnimation { duration: 120 } }
                            Column {
                                anchors.centerIn: parent
                                spacing: 7
                                Kirigami.Icon { source: modelData.icone; width: 38; height: 38; anchors.horizontalCenter: parent.horizontalCenter }
                                Text { text: modelData.nome; width: grade.cw - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: Kirigami.Theme.textColor; font.pixelSize: 13 }
                            }
                            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: m.abrirApp(modelData) }
                        }
                    }
                }
                Text { visible: m.recentes.length > 0; text: "Recentes"; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13; font.weight: Font.DemiBold }
                Grid {
                    id: rec
                    width: parent.width
                    columns: 2
                    columnSpacing: 2
                    rowSpacing: 2
                    Repeater {
                        model: m.recentes.slice(0, 6)
                        delegate: Linha { width: (rec.width - 2) / 2; nome: modelData.nome; icone: modelData.icone; sub: modelData.sub; onClicado: m.abrirRecente(modelData) }
                    }
                }
                Item { width: 1; height: 4 }
            }

            // resultados da busca
            Column {
                id: lista
                width: parent.width
                visible: m.resultados.length > 0
                Repeater {
                    model: m.resultados
                    delegate: Linha { width: lista.width; nome: modelData.nome; icone: modelData.icone; sub: modelData.sub; marcado: index === m.sel; onClicado: m.ativar(modelData); onPassou: m.sel = index }
                }
            }
        }

        // rodapé: usuário e botões
        Item {
            id: rodape
            width: parent.width
            height: 58
            Rectangle { width: parent.width + 36; x: -18; height: 1; color: Qt.rgba(1, 1, 1, 0.12) }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Arredondar {
                    width: 32; height: 32; raio: 16
                    Rectangle { anchors.fill: parent; color: Kirigami.Theme.highlightColor }
                    Text { anchors.centerIn: parent; text: m.usuario.charAt(0).toUpperCase(); color: Kirigami.Theme.highlightedTextColor; font.pixelSize: 15; font.bold: true }
                    Image { anchors.fill: parent; source: m.avatar; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(64, 64) }
                }
                Text { text: m.usuario; color: Kirigami.Theme.textColor; font.pixelSize: 14; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                Botao { icone: "configure"; onClicado: m.botaoAjustes() }
                Botao { icone: "sug-windows"; onClicado: m.botaoWindows() }
                Botao { icone: "system-lock-screen"; onClicado: m.botaoBloquear() }
                Botao { icone: "system-shutdown"; onClicado: m.botaoEnergia() }
            }
        }
    }

    component Linha: Rectangle {
        id: l
        property string nome
        property string icone
        property string sub
        property bool marcado: false
        signal clicado()
        signal passou()
        height: 46
        radius: 8
        color: (marcado || lma.containsMouse) ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
        Kirigami.Icon { id: li; source: l.icone; width: 28; height: 28; x: 10; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors { left: li.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            Text { width: parent.width; text: l.nome; color: Kirigami.Theme.textColor; font.pixelSize: 14; elide: Text.ElideRight }
            Text { width: parent.width; text: l.sub; visible: text !== ""; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13; elide: Text.ElideMiddle }
        }
        MouseArea { id: lma; anchors.fill: parent; hoverEnabled: true; onClicked: l.clicado(); onEntered: l.passou() }
    }
}
