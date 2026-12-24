// App de Ajustes do SUG, com as mesmas abas do protótipo:
// Wallpaper, Aparência, Ícones, Janelas, Barra, SUG e Sobre.
import QtQuick

Item {
    id: aj
    readonly property var abas: [["wall", "Wallpaper", "img"], ["look", "Aparência", "brush"], ["icons", "Ícones", "grid"], ["wins", "Janelas", "layout"], ["bar", "Barra", "bar"], ["sug", "SUG", "lamp"], ["about", "Sobre", "info"]]
    readonly property var c: Estado.cfg
    // apps que aparecem na lista de prioridades: os da barra, os do menu e os abertos agora
    readonly property var appsPrioridade: {
        const vistos = {}, L = []
        const add = (a) => { if (a && !vistos[a.id] && a.id !== "sug-ajustes" && a.id !== "sug-windows" && a.id !== "sug-carrossel") { vistos[a.id] = 1; L.push(a) } }
        Estado.barraFixos.forEach(add)
        Estado.grade.forEach(add)
        Estado.janelas.forEach(j => add(Estado.appPorId[j.app] || (j.app || j.classe ? { id: (j.app || j.classe), nome: j.classe || j.titulo, icone: j.app || j.classe } : null)))
        return L
    }
    readonly property var padraoPrioridade: ({ "org.kde.konsole": 2, "discord": 2, "com.discordapp.discord": 2, "org.kde.gwenview": 2, "org.kde.okular": 2,
        "org.kde.elisa": 3, "spotify": 3, "com.spotify.client": 3, "org.kde.kwrite": 3, "sug-tarefas": 3, "io.missioncenter.missioncenter": 3, "org.kde.kcalc": 3 })
    function nivel(id) {
        const k = String(id).toLowerCase(), p = c.prioridades || {}
        return k in p ? p[k] : (k in padraoPrioridade ? padraoPrioridade[k] : 1)
    }
    readonly property var appsIcones: [["files", "Arquivos"], ["term", "Terminal"], ["music", "Música"], ["monitor", "Gerenciador de tarefas"], ["settings", "Ajustes"], ["notes", "Notas"], ["walls", "Wallpapers"], ["view", "Imagens"], ["win", "Windows"]]

    Rectangle { anchors.fill: parent; color: Tema.vidro(Tema.solido ? 1 : Estado.desfoqueReal ? Tema.pa : Math.max(Tema.pa, 0.92)) }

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

    // barrinha de rolagem
    Rectangle {
        visible: rolo.contentHeight > rolo.height
        x: parent.width - 8; width: 4; radius: 2
        y: rolo.contentY / rolo.contentHeight * rolo.height + 4
        height: Math.max(30, rolo.height / rolo.contentHeight * rolo.height - 8)
        color: Tema.sel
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
                titulo: "Sons do sistema"
                Row {
                    spacing: 10
                    Seg { opcoes: [[true, "Ligados"], [false, "Desligados"]]; valor: aj.c.sons !== false; onEscolheu: (v) => Estado.ajustar({ sons: v }) }
                    Botao { texto: "Ouvir a abertura"; implicitHeight: 34; border.width: 1; border.color: Tema.linha; onClicado: Estado.som("abertura", true) }
                }
                Texto { texto: "No estilo Anos 2000 os sons ficam mais brilhantes, no clima de console antigo." }
            }
            Secao {
                titulo: "Proteção de tela"
                Seg { opcoes: [[0, "Nunca"], [5, "5 min"], [10, "10 min"], [20, "20 min"], [30, "30 min"]]; valor: aj.c.protecao; onEscolheu: (v) => Estado.ajustar({ protecao: v }) }
                Texto { texto: "Depois desse tempo parado, aparece o relógio sobre o wallpaper. Vídeo e jogo em tela cheia não ativam." }
            }
            Secao {
                titulo: "Widgets na área de trabalho"
                Row {
                    spacing: 8
                    Repeater {
                        model: [["relogio", "Relógio"], ["musica", "Música"], ["uso", "Uso do PC"], ["nota", "Nota"]]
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
                titulo: "Prioridade no mosaico"
                Texto { texto: "Quando você aperta Win+T, o principal fica com o espaço grande, e o médio e o de apoio vão pra uma coluna no canto. Arrastar uma janela em cima de outra troca as duas de lugar. Fora do mosaico fica flutuando, como um jogo ficaria." }
                Repeater {
                    model: aj.appsPrioridade
                    delegate: Row {
                        required property var modelData
                        spacing: 12
                        Image { source: Estado.icone(modelData.id, modelData.icone); width: 30; height: 30; sourceSize: Qt.size(60, 60); anchors.verticalCenter: parent.verticalCenter; asynchronous: true }
                        Text { width: 170; text: modelData.nome; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter }
                        Seg {
                            opcoes: [[1, "Principal"], [2, "Médio"], [3, "Apoio"], [0, "Fora"]]
                            valor: aj.nivel(modelData.id)
                            onEscolheu: (v) => Estado.mudarPrioridade(modelData.id, v)
                        }
                    }
                }
                Row { spacing: 8; Botao { texto: "Organizar agora"; destaque: true; implicitHeight: 34; onClicado: Estado.atalhoKwin("SUG Mosaico") } }
                Texto { texto: "Win+Shift+Seta pra cima deixa a janela atual como principal só desta vez. Win+Shift+Seta pra baixo, como apoio." }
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
            Secao { titulo: "Formato"; Seg { opcoes: [["flutuante", "Flutuante"], ["ilhas", "Ilhas"], ["colada", "Colada embaixo"]]; valor: aj.c.barra; onEscolheu: (v) => Estado.ajustar({ barra: v }) } }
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
                    Flickable {
                        id: rolaAscii
                        anchors.fill: parent; anchors.margins: 10
                        contentWidth: ascii.contentWidth; contentHeight: ascii.contentHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        TextEdit {
                            id: ascii
                            width: Math.max(rolaAscii.width, contentWidth)
                            text: Estado.logoAtual()
                            color: Tema.ink
                            selectionColor: Tema.acc
                            selectedTextColor: Tema.onacc
                            font.family: Tema.mono; font.pixelSize: 13
                            wrapMode: TextEdit.NoWrap
                            selectByMouse: true
                            Text { visible: !ascii.text; text: "(vazio = o poste do SUG)"; color: Tema.mut; font: ascii.font }
                        }
                        MouseArea { anchors.fill: parent; z: -1; onClicked: ascii.forceActiveFocus() }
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
                Botao { texto: "Ver as boas-vindas"; implicitHeight: 34; border.width: 1; border.color: Tema.linha; onClicado: { Estado.ajustesAberto = false; Estado.ajustar({ boasVindas: false }) } }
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
        Item {
            id: sl
            width: 340; height: 28
            anchors.verticalCenter: parent.verticalCenter
            property real value: fx.valor
            readonly property real pos: (value - fx.de) / (fx.ate - fx.de)
            Rectangle {
                y: parent.height / 2 - 3; width: parent.width; height: 6; radius: 3; color: Tema.hov
                Rectangle { width: sl.pos * parent.width; height: parent.height; radius: 3; color: Tema.acc }
            }
            Rectangle {
                x: sl.pos * (sl.width - width); y: parent.height / 2 - 9
                width: 18; height: 18; radius: 9; color: "white"; border.width: 1; border.color: Qt.rgba(0, 0, 0, 0.25)
                scale: ms.pressed ? 1.15 : 1
                Behavior on scale { NumberAnimation { duration: 120 } }
            }
            MouseArea {
                id: ms
                anchors.fill: parent
                function por(x) {
                    const k = Math.max(0, Math.min(1, x / width))
                    sl.value = Math.round((fx.de + k * (fx.ate - fx.de)) / fx.passo) * fx.passo
                }
                onPressed: (m) => por(m.x)
                onPositionChanged: (m) => { if (pressed) por(m.x) }
                onReleased: fx.mudou(sl.value)
                onWheel: (w) => { sl.value = Math.max(fx.de, Math.min(fx.ate, sl.value + (w.angleDelta.y > 0 ? fx.passo : -fx.passo))); fx.mudou(sl.value) }
            }
            Connections { target: fx; function onValorChanged() { if (!ms.pressed) sl.value = fx.valor } }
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
