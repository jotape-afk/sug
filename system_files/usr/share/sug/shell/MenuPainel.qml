// Menu iniciar do protótipo: busca, Aplicativos, Recentes e o rodapé com você, Ajustes, Windows, Bloquear e Energia.
import QtQuick
import QtQuick.Controls

FocusScope {
    id: m
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    signal fechar()

    readonly property var ajustes: [
        ["Ajustes do SUG", "a:wall"], ["Aparência e estilo", "a:look"], ["Estilo dos ícones do SUG", "a:icons"], ["Barra", "a:bar"],
        ["Símbolo e logo do terminal", "a:sug"], ["Trocar wallpaper", "carrossel"], ["Transição: círculo", "t:circulo"], ["Transição: onda", "t:onda"], ["Transição: deslizar", "t:deslizar"],
        ["Transição: esmaecer", "t:esmaecer"], ["Transição: aleatória", "t:aleatoria"],
        ["Estilo dos ícones", "systemsettings kcm_icons"], ["Prioridade no mosaico", "sug mosaico"], ["Cor de destaque", "systemsettings kcm_colors"],
        ["Atalhos do teclado", "systemsettings kcm_keys"], ["Monitores e resolução", "systemsettings kcm_kscreen"], ["Som", "systemsettings kcm_pulseaudio"],
        ["Wi-Fi e internet", "systemsettings kcm_networkmanagement"], ["Bluetooth", "systemsettings kcm_bluetooth"], ["Mouse", "systemsettings kcm_mouse"],
        ["Data e hora", "systemsettings kcm_clock"], ["Aplicativos padrão", "systemsettings kcm_componentchooser"], ["Gerenciador de tarefas", "sug tarefas"],
        ["Atualizar o sistema", "konsole -e sug atualizar"], ["Mudar o símbolo do terminal", "konsole -e sug logo"]
    ]

    property var resultados: []
    property int sel: 0

    function limpa(s) { return String(s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function buscar() {
        const q = limpa(campo.text.trim())
        if (!q) { resultados = []; return }
        const r = []
        Estado.apps.forEach(a => {
            const n = limpa(a.nome)
            const p = n.startsWith(q) ? 0 : n.split(/\s+/).some(w => w.startsWith(q)) ? 1 : (n.includes(q) || limpa(a.extra).includes(q)) ? 2 : -1
            if (p >= 0) r.push({ p: p, nome: a.nome, icone: Estado.icone(a.id, a.icone), sub: "Aplicativo", f: () => Estado.abrirApp(a) })
        })
        ajustes.forEach(s => { if (limpa(s[0]).includes(q)) r.push({ p: 3, nome: s[0], icone: Tema.iconeSug("settings"), sub: "Ajustes", f: () => m.ajuste(s[1]) }) })
        Estado.recentes.forEach(x => { if (limpa(x.nome).includes(q)) r.push({ p: 4, nome: x.nome, icone: "image://icon/" + x.icone, sub: x.sub, f: () => Estado.rodar(["xdg-open", x.url]) }) })
        r.sort((a, b) => a.p - b.p)
        r.length = Math.min(r.length, 14)
        const t = campo.text.trim()
        r.push({ p: 9, nome: "Pesquisar “" + t + "” em tudo", glifo: "search", sub: "Arquivos, contas e mais", f: () => Estado.rodar(["gdbus", "call", "--session", "--dest", "org.kde.krunner", "--object-path", "/App", "--method", "org.kde.krunner.App.query", t]) })
        resultados = r
        sel = 0
    }
    function ajuste(c) {
        if (c === "carrossel") { Estado.carrosselAberto = true; return }
        if (c.startsWith("t:")) { Estado.mudarTransicao(c.slice(2)); return }
        if (c.startsWith("a:")) { Estado.ajustesAba = c.slice(2); Estado.ajustesAberto = true; return }
        Estado.sh(c)
    }
    function rodar(f) { m.fechar(); f() }
    function limpar() { campo.text = ""; resultados = []; campo.forceActiveFocus() }

    Vidro { anchors.fill: parent; raio: Tema.raio * 1.1; gx: m.gx; gy: m.gy; tw: m.tw; th: m.th }

    Column {
        id: col
        anchors.fill: parent
        anchors.margins: 18
        anchors.bottomMargin: 0
        spacing: 14

        // busca
        Rectangle {
            id: caixa
            width: parent.width; height: 42
            radius: Tema.raio * 0.7
            color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            border.color: campo.activeFocus ? Tema.acc : Qt.rgba(1, 1, 1, 0.12)
            Glifo { id: lupa; nome: "search"; x: 13; anchors.verticalCenter: parent.verticalCenter }
            TextInput {
                id: campo
                anchors { left: lupa.right; right: parent.right; leftMargin: 9; rightMargin: 13; verticalCenter: parent.verticalCenter }
                focus: true
                color: Tema.ink
                selectionColor: Tema.acc
                selectedTextColor: Tema.onacc
                font.family: Tema.fonte
                font.pixelSize: 16
                clip: true
                onTextChanged: m.buscar()
                Keys.onPressed: (e) => {
                    const n = m.resultados.length
                    if (e.key === Qt.Key_Escape) { m.fechar(); e.accepted = true; return }
                    if (!n) return
                    if (e.key === Qt.Key_Down) { m.sel = (m.sel + 1) % n; e.accepted = true }
                    else if (e.key === Qt.Key_Up) { m.sel = (m.sel - 1 + n) % n; e.accepted = true }
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { m.rodar(m.resultados[m.sel].f); e.accepted = true }
                }
                Text { visible: !campo.text; text: "Pesquisar aplicativos, arquivos e ajustes"; color: Tema.mut; font: campo.font; anchors.verticalCenter: parent.verticalCenter }
            }
        }

        Flickable {
            id: rolo
            width: parent.width
            height: parent.height - caixa.height - rodape.height - col.spacing * 2
            contentHeight: m.resultados.length ? lista.height : inicio.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 6 }

            Column {
                id: inicio
                width: parent.width
                spacing: 14
                visible: !m.resultados.length
                Text { text: "Aplicativos"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold }
                Grid {
                    id: grade
                    width: parent.width
                    columns: Math.max(1, Math.floor((width + 4) / 92))
                    columnSpacing: 4; rowSpacing: 4
                    readonly property real cw: (width - (columns - 1) * 4) / columns
                    Repeater {
                        model: Estado.grade
                        delegate: Rectangle {
                            required property var modelData
                            width: grade.cw; height: 84
                            radius: Tema.raio * 0.55
                            color: ma.containsMouse ? Tema.hov : "transparent"
                            Column {
                                anchors.centerIn: parent
                                spacing: 7
                                Image { source: Estado.icone(modelData.id, modelData.icone); width: 38; height: 38; sourceSize: Qt.size(76, 76); anchors.horizontalCenter: parent.horizontalCenter; asynchronous: true }
                                Text { text: modelData.nome; width: grade.cw - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13 }
                            }
                            scale: ma.pressed ? 0.95 : 1
                            Behavior on scale { NumberAnimation { duration: 110 } }
                            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: m.rodar(() => Estado.abrirApp(modelData)) }
                        }
                    }
                }
                Text { visible: Estado.recentes.length > 0; text: "Recentes"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; font.weight: Font.DemiBold }
                Grid {
                    id: rec
                    width: parent.width
                    columns: 2; columnSpacing: 2; rowSpacing: 2
                    Repeater {
                        model: Estado.recentes.slice(0, 6)
                        delegate: Linha {
                            required property var modelData
                            width: (rec.width - 2) / 2
                            nome: modelData.nome; icone: "image://icon/" + modelData.icone; sub: modelData.sub
                            onClicado: m.rodar(() => Estado.rodar(["xdg-open", modelData.url]))
                        }
                    }
                }
                Item { width: 1; height: 4 }
            }

            Column {
                id: lista
                width: parent.width
                visible: m.resultados.length > 0
                Repeater {
                    model: m.resultados
                    delegate: Linha {
                        required property var modelData
                        required property int index
                        width: lista.width
                        nome: modelData.nome; icone: modelData.icone || ""; glifo: modelData.glifo || ""; sub: modelData.sub
                        marcado: index === m.sel
                        onClicado: m.rodar(modelData.f)
                        onPassou: m.sel = index
                    }
                }
            }
        }

        // rodapé
        Item {
            id: rodape
            width: parent.width; height: 58
            Rectangle { width: parent.width + 36; x: -18; height: 1; color: Tema.linha }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Item {
                    width: 32; height: 32
                    Image { id: ava; anchors.fill: parent; source: Estado.wallUrl; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(64, 64); visible: false; layer.enabled: true }
                    Rectangle { id: avm; anchors.fill: parent; radius: 16; visible: false; layer.enabled: true }
                    Arredondado { anchors.fill: parent; fonte: ava; mascara: avm }
                }
                Text { text: Estado.usuario; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                Botao { glifo: "brush"; onClicado: m.rodar(() => { Estado.ajustesAba = "wall"; Estado.ajustesAberto = true }) }
                Botao { glifo: "win"; onClicado: m.rodar(() => Estado.rodar(["sug-windows"])) }
                Botao { glifo: "lock"; onClicado: m.rodar(() => Estado.rodar(["loginctl", "lock-session"])) }
                Botao { glifo: "power"; onClicado: m.rodar(() => Estado.sh("gdbus call --session --dest org.kde.LogoutPrompt --object-path /LogoutPrompt --method org.kde.LogoutPrompt.promptAll || gdbus call --session --dest org.kde.ksmserver --object-path /KSMServer --method org.kde.KSMServerInterface.logout 1 0 0")) }
            }
        }
    }

    component Linha: Rectangle {
        id: l
        property string nome
        property url icone
        property string glifo: ""
        property string sub
        property bool marcado: false
        signal clicado()
        signal passou()
        height: 46
        radius: Tema.raio * 0.55
        color: (marcado || lma.containsMouse) ? Tema.hov : "transparent"
        Image { id: li; visible: !l.glifo; source: l.icone; width: 28; height: 28; sourceSize: Qt.size(56, 56); x: 10; anchors.verticalCenter: parent.verticalCenter; asynchronous: true }
        Glifo { visible: !!l.glifo; nome: l.glifo; width: 22; height: 22; x: 13; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors { left: parent.left; leftMargin: 49; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            Text { width: parent.width; text: l.nome; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; elide: Text.ElideRight }
            Text { width: parent.width; text: l.sub; visible: text !== ""; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; elide: Text.ElideMiddle }
        }
        MouseArea { id: lma; anchors.fill: parent; hoverEnabled: true; onClicked: l.clicado(); onEntered: l.passou() }
    }
}
