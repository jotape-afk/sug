// App de Ajustes do SUG, com as mesmas abas do protótipo:
// Wallpaper, Aparência, Ícones, Janelas, Barra, SUG e Sobre.
import QtQuick
import QtQuick.Controls

Item {
    id: aj
    readonly property var abas: [["wall", "Wallpaper", "img"], ["look", "Aparência", "brush"], ["icons", "Ícones", "grid"], ["wins", "Janelas", "layout"], ["bar", "Barra", "bar"], ["sug", "SUG", "lamp"], ["about", "Sobre", "info"]]
    readonly property var c: Estado.cfg
    readonly property var appsIcones: [["files", "Arquivos"], ["term", "Terminal"], ["music", "Música"], ["monitor", "Gerenciador de tarefas"], ["settings", "Ajustes"], ["notes", "Notas"], ["walls", "Wallpapers"], ["view", "Imagens"], ["win", "Windows"]]

    Rectangle { anchors.fill: parent; color: Tema.vidro(Tema.solido ? 1 : Math.max(Tema.pa, 0.92)) }

    // ---------- abas ----------
    Column {
        id: nav
        x: 12; y: 12
        width: 196
        spacing: 2
        Repeater {
            model: aj.abas
            delegate: Rectangle {
                required property var modelData
                width: nav.width; height: 38
                radius: Tema.raio * 0.55
                readonly property bool on: Estado.ajustesAba === modelData[0]
                color: on ? Tema.sel : na.containsMouse ? Tema.hov : "transparent"
                Row {
                    x: 12; anchors.verticalCenter: parent.verticalCenter
                    spacing: 11
                    Glifo { nome: modelData[2]; anchors.verticalCenter: parent.verticalCenter }
                    Text { text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: parent.parent.on ? Font.DemiBold : Font.Normal; anchors.verticalCenter: parent.verticalCenter }
                }
                Rectangle { visible: parent.on; width: 3; height: 16; radius: 2; color: Tema.acc; x: 3; anchors.verticalCenter: parent.verticalCenter }
                MouseArea { id: na; anchors.fill: parent; hoverEnabled: true; onClicked: { Estado.ajustesAba = modelData[0]; rolo.contentY = 0 } }
            }
        }
    }
    Rectangle { x: nav.x + nav.width + 11; y: 0; width: 1; height: parent.height; color: Tema.linha }

    // ---------- conteúdo ----------
    Flickable {
        id: rolo
        x: nav.x + nav.width + 24
        width: parent.width - x
        height: parent.height
        contentHeight: corpo.height + 40
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 6 }
        Column {
            id: corpo
            x: 6; y: 22
            width: rolo.width - 40
            spacing: 22
            Loader {
                width: parent.width
                sourceComponent: ({ wall: abaWall, look: abaLook, icons: abaIcons, wins: abaWins, bar: abaBar, sug: abaSug, about: abaAbout })[Estado.ajustesAba] || abaWall
            }
        }
    }

    // ================= abas =================
    Component {
        id: abaWall
        Column {
            spacing: 22
            Titulo { texto: "Wallpaper" }
            Grid {
                width: parent.width
                columns: Math.max(2, Math.floor(width / 132))
                spacing: 10
                readonly property real cw: (width - (columns - 1) * 10) / columns
                Repeater {
                    model: Estado.walls
                    delegate: Item {
                        required property var modelData
                        required property int index
                        width: parent.cw; height: width * 0.62
                        Image { id: mi; anchors.fill: parent; source: "file://" + encodeURI(modelData.mini || modelData.imagem); sourceSize: Qt.size(260, 160); fillMode: Image.PreserveAspectCrop; visible: false; layer.enabled: true; asynchronous: true }
                        Rectangle { id: mm; anchors.fill: parent; radius: Tema.raio * 0.6; visible: false; layer.enabled: true }
                        Arredondado { anchors.fill: parent; fonte: mi; mascara: mm }
                        Rectangle { anchors.fill: parent; radius: mm.radius; color: "transparent"; border.width: modelData.imagem === Estado.wallImagem ? 3 : (wa.containsMouse ? 1 : 0); border.color: modelData.imagem === Estado.wallImagem ? Tema.acc : Tema.linha }
                        MouseArea { id: wa; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.aplicarWall(modelData.imagem, undefined, 0.5, 0.5) }
                    }
                }
                Rectangle {
                    width: parent.cw; height: width * 0.62
                    radius: Tema.raio * 0.6
                    color: Tema.hov
                    border.width: 1; border.color: Tema.linha
                    Column { anchors.centerIn: parent; spacing: 4; Glifo { nome: "plus"; anchors.horizontalCenter: parent.horizontalCenter } Text { text: "Adicionar"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13 } }
                    MouseArea { anchors.fill: parent; onClicked: Estado.adicionarFotos() }
                }
            }
            Texto { texto: "Suas fotos ficam em .local/share/wallpapers. No carrossel (Win+W), selecione uma foto sua e aperte Delete pra tirar." }
            Secao {
                titulo: "Transição"
                Seg { opcoes: [["circulo", "Círculo suave"], ["onda", "Onda"], ["deslizar", "Deslizar"], ["esmaecer", "Suave"], ["aleatoria", "Aleatória"]]; valor: Estado.transicao; onEscolheu: (v) => Estado.mudarTransicao(v) }
                Texto { texto: "No carrossel, a foto escolhida sempre se abre a partir do próprio cartão." }
            }
            Secao {
                titulo: "Trocar sozinho"
                Seg { opcoes: [[0, "Nunca"], [60, "1 minuto"], [600, "10 minutos"], [3600, "1 hora"]]; valor: aj.c.trocarSozinho; onEscolheu: (v) => Estado.ajustar({ trocarSozinho: v }) }
            }
        }
    }

    Component {
        id: abaLook
        Column {
            spacing: 22
            Titulo { texto: "Aparência" }
            Secao {
                titulo: "Estilo"
                Row {
                    spacing: 12
                    Repeater {
                        model: [["vidro", "Vidro", "O estilo do vídeo"], ["anos2000", "Anos 2000", "Brilho e plástico"], ["solido", "Sólido", "Sem transparência, mais leve"]]
                        delegate: Rectangle {
                            required property var modelData
                            width: 168; height: 152
                            radius: Tema.raio * 0.7
                            readonly property bool on: aj.c.estilo === modelData[0]
                            color: on ? Tema.sel : ea.containsMouse ? Tema.hov : "transparent"
                            border.width: on ? 2 : 1; border.color: on ? Tema.acc : Tema.linha
                            // miniatura: o wallpaper com uma janela e a barra no estilo
                            Item {
                                id: pv
                                x: 10; y: 10; width: parent.width - 20; height: 88
                                Image { id: pvi; anchors.fill: parent; source: Estado.wallUrl; sourceSize: Qt.size(300, 170); fillMode: Image.PreserveAspectCrop; visible: false; layer.enabled: true }
                                Rectangle { id: pvm; anchors.fill: parent; radius: 8; visible: false; layer.enabled: true }
                                Arredondado { anchors.fill: parent; fonte: pvi; mascara: pvm }
                                Rectangle {
                                    x: 18; y: 12; width: parent.width - 36; height: 52; radius: modelData[0] === "anos2000" ? 5 : 7
                                    color: modelData[0] === "solido" ? Tema.pnl : modelData[0] === "anos2000" ? "#eef3f7" : Qt.rgba(Tema.pnl.r, Tema.pnl.g, Tema.pnl.b, 0.62)
                                    border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.2)
                                    Rectangle { visible: modelData[0] === "anos2000"; width: parent.width; height: 10; radius: 5; color: Tema.acc }
                                }
                                Rectangle {
                                    readonly property bool dock: modelData[0] === "anos2000"
                                    x: dock ? 0 : 8; y: parent.height - (dock ? 12 : 16); width: parent.width - (dock ? 0 : 16); height: dock ? 12 : 10
                                    radius: dock ? 0 : 5
                                    color: dock ? Tema.acc : modelData[0] === "solido" ? Tema.pnl : Qt.rgba(Tema.pnl.r, Tema.pnl.g, Tema.pnl.b, 0.62)
                                }
                            }
                            Column {
                                x: 12; y: pv.y + pv.height + 9
                                Text { text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.DemiBold }
                                Text { text: modelData[2]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12 }
                            }
                            MouseArea { id: ea; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.mudarEstilo(modelData[0]) }
                        }
                    }
                }
            }
            Secao {
                titulo: "Tema"
                Seg { opcoes: [["escuro", "Escuro"], ["claro", "Claro"]]; valor: aj.c.tema; onEscolheu: (v) => Estado.ajustar({ tema: v }) }
            }
            Secao {
                titulo: "Cor de destaque"
                Row {
                    spacing: 8
                    Botao { texto: "Do wallpaper"; ligado: !aj.c.acc; implicitHeight: 34; border.width: 1; border.color: !aj.c.acc ? Tema.acc : Tema.linha; onClicado: Estado.ajustar({ acc: "" }) }
                    Repeater {
                        model: Tema.coresProntas
                        delegate: Rectangle {
                            required property var modelData
                            width: 34; height: 34; radius: 17
                            color: modelData[0]
                            border.width: aj.c.acc === modelData[0] ? 3 : 0
                            border.color: Tema.ink
                            MouseArea { anchors.fill: parent; onClicked: Estado.ajustar({ acc: modelData[0] }) }
                        }
                    }
                    Botao { glifo: "plus"; implicitWidth: 34; implicitHeight: 34; radius: 17; border.width: 1; border.color: Tema.linha; onClicado: Estado.escolherOutraCor() }
                }
                Texto { texto: "A cor vale pra barra, o menu, as bordas das janelas e os programas do KDE." }
            }
            Secao {
                titulo: "Janelas e painéis"
                Faixa { rotulo: "Opacidade"; de: 0.3; ate: 1; passo: 0.02; valor: aj.c.pa; sufixo: "%"; mult: 100; onMudou: (v) => Estado.ajustar({ pa: v }) }
                Faixa { rotulo: "Desfoque"; de: 0; ate: 60; passo: 1; valor: aj.c.desfoque; sufixo: " px"; onMudou: (v) => Estado.ajustar({ desfoque: v }) }
                Faixa { rotulo: "Cantos"; de: 0; ate: 26; passo: 1; valor: aj.c.raio; sufixo: " px"; onMudou: (v) => Estado.ajustar({ raio: v }) }
                Interruptor { texto: "Programas do KDE com vidro (Dolphin, Configurações, Konsole...)"; ligado: aj.c.vidroNosProgramas; onTrocou: (v) => Estado.ajustar({ vidroNosProgramas: v }) }
                Texto { texto: "Os programas do KDE pegam o vidro quando abrem de novo." }
            }
            Secao {
                titulo: "Animações"
                Seg { opcoes: [[0.6, "Rápidas"], [1, "Normais"], [1.6, "Lentas"]]; valor: aj.c.velocidade; onEscolheu: (v) => Estado.ajustar({ velocidade: v }) }
            }
            Secao {
                titulo: "Widgets na área de trabalho"
                Row {
                    spacing: 8
                    Repeater {
                        model: [["relogio", "Relógio"], ["musica", "Música"], ["uso", "Uso do PC"]]
                        delegate: Botao {
                            required property var modelData
                            readonly property bool on: !!aj.c.widgets[modelData[0]]
                            glifo: on ? "check" : "plus"
                            texto: modelData[1]
                            implicitHeight: 34
                            ligado: on
                            border.width: 1; border.color: on ? Tema.acc : Tema.linha
                            onClicado: { const w = Object.assign({}, aj.c.widgets); w[modelData[0]] = !on; Estado.ajustar({ widgets: w }) }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: abaIcons
        Column {
            spacing: 22
            Titulo { texto: "Ícones" }
            Secao {
                titulo: "Estilo"
                Grid {
                    columns: 2
                    spacing: 10
                    Repeater {
                        model: Tema.pacotes
                        delegate: Rectangle {
                            id: cartaoPacote
                            required property var modelData
                            width: (corpo.width - 10) / 2; height: 96
                            radius: Tema.raio * 0.7
                            readonly property bool on: aj.c.icones === modelData[0]
                            color: on ? Tema.sel : pa.containsMouse ? Tema.hov : "transparent"
                            border.width: on ? 2 : 1; border.color: on ? Tema.acc : Tema.linha
                            Row {
                                x: 12; y: 12
                                spacing: 4
                                Repeater {
                                    model: ["files", "music", "term", "notes", "settings", "win"]
                                    delegate: Image { required property var modelData; source: Tema.iconeSug(modelData, cartaoPacote.modelData[0]); width: 36; height: 36; sourceSize: Qt.size(72, 72) }
                                }
                            }
                            Column {
                                x: 14; y: 56
                                Text { text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.DemiBold }
                                Text { text: modelData[2]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12 }
                            }
                            MouseArea { id: pa; anchors.fill: parent; hoverEnabled: true; onClicked: Estado.ajustar({ icones: modelData[0] }) }
                        }
                    }
                }
                Texto { texto: "Vale pros apps do sistema (arquivos, terminal, ajustes...). Programas como Steam e Firefox ficam com o ícone deles." }
            }
            Secao {
                titulo: "Seus ícones"
                Texto { texto: "Troque o ícone de qualquer app do sistema por uma imagem sua. PNG com fundo transparente fica melhor." }
                Repeater {
                    model: aj.appsIcones
                    delegate: Row {
                        required property var modelData
                        spacing: 10
                        Image { source: Tema.iconeSug(modelData[0]); width: 34; height: 34; sourceSize: Qt.size(68, 68); anchors.verticalCenter: parent.verticalCenter }
                        Text { width: 190; text: modelData[1]; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                        Botao { texto: "Trocar"; implicitHeight: 32; border.width: 1; border.color: Tema.linha; anchors.verticalCenter: parent.verticalCenter
                            onClicado: Estado.escolherImagemPara(modelData[0], (f) => { const m = Object.assign({}, aj.c.meusIcones); m[modelData[0]] = f; Estado.ajustar({ meusIcones: m }) }) }
                        Botao { visible: !!aj.c.meusIcones[modelData[0]]; texto: "Padrão"; implicitHeight: 32; anchors.verticalCenter: parent.verticalCenter
                            onClicado: { const m = Object.assign({}, aj.c.meusIcones); delete m[modelData[0]]; Estado.ajustar({ meusIcones: m }) } }
                    }
                }
            }
        }
    }

    Component {
        id: abaWins
        Column {
            spacing: 22
            Titulo { texto: "Janelas" }
            Secao {
                titulo: "Mosaico"
                Texto { texto: "Win+T organiza as janelas. O principal (pasta, navegador, jogo) fica com o espaço grande; médio e apoio (música, notas, terminal) vão pra uma coluna no canto. Arrastar uma janela em cima de outra troca as duas de lugar." }
                Texto { texto: "Win+Shift+Seta pra cima deixa a janela atual como principal. Win+Shift+Seta pra baixo deixa como apoio." }
                Row { spacing: 8; Botao { texto: "Organizar agora"; destaque: true; implicitHeight: 34; onClicado: Estado.atalhoKwin("SUG Mosaico") } }
            }
            Secao {
                titulo: "Encaixar"
                Texto { texto: "Arraste uma janela até a borda da tela pra ela ocupar metade, ou até um canto pra ocupar um quarto. Win+Setas faz o mesmo pelo teclado." }
            }
        }
    }

    Component {
        id: abaBar
        Column {
            spacing: 22
            Titulo { texto: "Barra" }
            Secao { titulo: "Formato"; Seg { opcoes: [["flutuante", "Flutuante"], ["colada", "Colada embaixo"]]; valor: aj.c.barra; onEscolheu: (v) => Estado.ajustar({ barra: v }) } }
            Secao { titulo: "Ícones"; Seg { opcoes: [["centro", "No centro"], ["esquerda", "Na esquerda"]]; valor: aj.c.alinhar; onEscolheu: (v) => Estado.ajustar({ alinhar: v }) } }
            Secao { Faixa { rotulo: "Altura"; de: 44; ate: 68; passo: 2; valor: aj.c.altura; sufixo: " px"; onMudou: (v) => Estado.ajustar({ altura: v }) } }
            Secao { titulo: "Mostrar"; Seg { opcoes: [[true, "Com medidores"], [false, "Sem medidores"]]; valor: aj.c.medidores; onEscolheu: (v) => Estado.ajustar({ medidores: v }) } }
        }
    }

    Component {
        id: abaSug
        Column {
            spacing: 22
            Titulo { texto: "SUG" }
            Texto { texto: "So us guri, versão " + Estado.versao + "." }
            Secao {
                titulo: "Símbolo do sistema"
                Texto { texto: "Aparece no botão do menu iniciar. Use uma imagem sua, de preferência PNG com fundo transparente." }
                Row {
                    spacing: 10
                    Image { source: Tema.iconeSug("start"); width: 48; height: 48; sourceSize: Qt.size(96, 96); anchors.verticalCenter: parent.verticalCenter }
                    Botao { texto: "Trocar símbolo"; destaque: true; implicitHeight: 34; anchors.verticalCenter: parent.verticalCenter; onClicado: Estado.escolherImagemPara("simbolo", (f) => Estado.ajustar({ simbolo: f })) }
                    Botao { visible: !!aj.c.simbolo; texto: "Voltar ao poste"; implicitHeight: 34; anchors.verticalCenter: parent.verticalCenter; onClicado: Estado.ajustar({ simbolo: "" }) }
                }
            }
            Secao {
                titulo: "Logo do terminal"
                Texto { texto: "Cole aqui o seu desenho em ASCII. Ele aparece quando o terminal abre e com os comandos sistema ou logo." }
                Rectangle {
                    width: parent.width; height: 220
                    radius: Tema.raio * 0.5
                    color: Qt.rgba(0, 0, 0, Tema.claro ? 0.06 : 0.25)
                    border.width: 1; border.color: Tema.linha
                    ScrollView {
                        anchors.fill: parent; anchors.margins: 8
                        TextArea {
                            id: ascii
                            text: Estado.logoAtual()
                            placeholderText: "(vazio = o poste do SUG)"
                            color: Tema.ink
                            font.family: Tema.mono; font.pixelSize: 13
                            wrapMode: TextEdit.NoWrap
                            background: null
                        }
                    }
                }
                Row {
                    spacing: 8
                    Botao { texto: "Usar no terminal"; destaque: true; implicitHeight: 34; onClicado: Estado.salvarLogo(ascii.text) }
                    Botao { texto: "Voltar ao poste"; implicitHeight: 34; onClicado: { ascii.text = ""; Estado.salvarLogo("") } }
                }
            }
        }
    }

    Component {
        id: abaAbout
        Column {
            spacing: 22
            Titulo { texto: "SUG " + Estado.versao }
            Texto { texto: "Linux feito pra parecer o Windows, mais leve e com a cara do protótipo. Base: Bazzite (Fedora), com o KDE cuidando das janelas e a interface do SUG por cima." }
            Secao {
                titulo: "Atalhos"
                Repeater {
                    model: [["Windows", "Menu iniciar"], ["Win+W", "Escolher wallpaper"], ["Win+Shift+W", "Próximo wallpaper"], ["Win+T", "Janelas em mosaico"], ["Win+E", "Arquivos"],
                            ["Win+D", "Mostrar a área de trabalho"], ["Win+I", "Ajustes do SUG"], ["Win+V", "Área de transferência"], ["Win+Shift+S", "Captura de tela"],
                            ["Ctrl+Shift+Esc", "Gerenciador de tarefas"], ["Win+L", "Bloquear a tela"], ["Alt+Tab", "Trocar de janela"]]
                    delegate: Row {
                        required property var modelData
                        spacing: 10
                        Text { width: 130; text: modelData[0]; color: Tema.ink; font.family: Tema.mono; font.pixelSize: 13; font.weight: Font.Bold }
                        Text { text: modelData[1]; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13 }
                    }
                }
            }
            Row {
                spacing: 8
                Botao { texto: "Procurar atualizações"; destaque: true; implicitHeight: 34; onClicado: Estado.rodar(["konsole", "--hold", "-e", "sug", "atualizar"]) }
                Botao { texto: "Diagnóstico"; implicitHeight: 34; border.width: 1; border.color: Tema.linha; onClicado: Estado.rodar(["konsole", "--hold", "-e", "sug", "diagnostico"]) }
            }
        }
    }

    // ================= pecinhas =================
    component Titulo: Text { property string texto; text: texto; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 30; font.weight: Font.DemiBold }
    component Texto: Text { property string texto; text: texto; width: parent ? parent.width : 500; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 14; wrapMode: Text.WordWrap; lineHeight: 1.15 }
    component Secao: Column {
        property string titulo: ""
        width: parent ? parent.width : 500
        spacing: 10
        Text { visible: parent.titulo !== ""; text: parent.titulo; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 15; font.weight: Font.DemiBold }
    }
    component Seg: Rectangle {
        id: sg
        property var opcoes: []
        property var valor
        signal escolheu(var v)
        width: linhaSeg.implicitWidth + 8; height: 38
        radius: Tema.raio * 0.6
        color: Tema.hov
        Row {
            id: linhaSeg
            x: 4; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: sg.opcoes
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool on: String(sg.valor) === String(modelData[0])
                    width: ts.implicitWidth + 26; height: 30
                    radius: Tema.raio * 0.45
                    color: on ? Tema.acc : sa.containsMouse ? Tema.hov : "transparent"
                    Behavior on color { ColorAnimation { duration: 160 } }
                    Text { id: ts; anchors.centerIn: parent; text: modelData[1]; color: parent.on ? Tema.onacc : Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; font.weight: parent.on ? Font.DemiBold : Font.Normal }
                    MouseArea { id: sa; anchors.fill: parent; hoverEnabled: true; onClicked: sg.escolheu(modelData[0]) }
                }
            }
        }
    }
    component Faixa: Row {
        id: fx
        property string rotulo
        property real de: 0
        property real ate: 1
        property real passo: 0.01
        property real valor: 0
        property string sufixo: ""
        property real mult: 1
        signal mudou(real v)
        spacing: 14
        Text { width: 110; text: fx.rotulo; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
        Slider {
            id: sl
            width: 340
            from: fx.de; to: fx.ate; stepSize: fx.passo
            value: fx.valor
            onMoved: fx.mudou(Math.round(value / fx.passo) * fx.passo)
            background: Rectangle {
                x: sl.leftPadding; y: sl.topPadding + sl.availableHeight / 2 - 3
                width: sl.availableWidth; height: 6; radius: 3; color: Tema.hov
                Rectangle { width: sl.visualPosition * parent.width; height: parent.height; radius: 3; color: Tema.acc }
            }
            handle: Rectangle {
                x: sl.leftPadding + sl.visualPosition * (sl.availableWidth - width); y: sl.topPadding + sl.availableHeight / 2 - 9
                width: 18; height: 18; radius: 9; color: "white"; border.width: 1; border.color: Qt.rgba(0, 0, 0, 0.25)
            }
        }
        Text { width: 70; text: Math.round(sl.value * fx.mult) + fx.sufixo; color: Tema.mut; font.family: Tema.mono; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
    }
    component Interruptor: Row {
        id: it
        property string texto
        property bool ligado
        signal trocou(bool v)
        spacing: 12
        Rectangle {
            width: 42; height: 24; radius: 12
            color: it.ligado ? Tema.acc : Tema.sel
            Behavior on color { ColorAnimation { duration: 160 } }
            Rectangle { width: 18; height: 18; radius: 9; y: 3; x: it.ligado ? 21 : 3; color: "white"; Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } } }
            MouseArea { anchors.fill: parent; onClicked: it.trocou(!it.ligado) }
        }
        Text { text: it.texto; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter; width: (it.parent ? it.parent.width : 560) - 60; wrapMode: Text.WordWrap }
    }
}
