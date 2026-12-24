//@ pragma UseQApplication
// Interface do SUG (0.5): wallpaper com as trocas, barra, menu iniciar, carrossel, widgets e notificações,
// do jeito do protótipo. As janelas continuam com o KWin (o gerenciador de janelas do KDE).
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: raiz
    readonly property var principal: Quickshell.screens.length ? Quickshell.screens[0] : null

    // a cor do tema segue o wallpaper
    Connections {
        target: Estado
        function onWallImagemChanged() { raiz.temaDoWall() }
    }
    function temaDoWall() {
        const p = Estado.paletas[Estado.wallImagem]
        if (p) { Tema.aplicar(p); acento.restart() }
        else paletaLoader.pedir(Estado.wallImagem)
    }
    // bordas das janelas e programas do KDE acompanham as cores e o estilo
    Connections {
        target: Tema
        function onAccChanged() { Estado.atualizarJanelas() }
        function onPnlChanged() { Estado.atualizarJanelas() }
    }
    Connections { target: Estado; function onCfgChanged() { Estado.atualizarJanelas(); acento.restart() } }
    QtObject {
        id: paletaLoader
        property string pedido: ""
        function pedir(c) { pedido = c }
    }
    // passa a cor de destaque pros programas do KDE também (com um respiro, pra não repetir a cada troca rápida)
    Timer { id: acento; interval: 1200; onTriggered: Estado.rodar(["plasma-apply-colorscheme", "--accent-color", Tema.hex(Tema.acc)]) }

    Variants {
        model: Quickshell.screens
        Scope {
            id: tela
            required property var modelData
            readonly property bool ehPrincipal: modelData === raiz.principal
            readonly property real largura: modelData.width
            readonly property real altura: modelData.height

            // ---------- wallpaper ----------
            PanelWindow {
                id: fundo
                screen: tela.modelData
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Background
                WlrLayershell.namespace: "sug-fundo"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
                color: "#0b1117"

                Paleta {
                    visible: tela.ehPrincipal
                    imagem: tela.ehPrincipal ? paletaLoader.pedido : ""
                    onPronta: (img, p) => {
                        const m = Object.assign({}, Estado.paletas); m[img] = p; Estado.paletas = m
                        if (img === Estado.wallImagem) { Tema.aplicar(p); acento.restart() }
                        Estado.salvar()
                    }
                }
                FundoVista {
                    anchors.fill: parent
                    fonte: Estado.wallUrl
                    transicao: Estado.transicaoAgora
                    origemX: Estado.origemX
                    origemY: Estado.origemY
                    cartao: Estado.cartao
                    velocidade: Tema.velocidade
                }
                // ícones da área de trabalho, quadrado de seleção e botão direito
                MesaIcones {
                    id: mesaIcones
                    anchors.fill: parent
                    mostrarIcones: tela.ehPrincipal
                    onFecharMenus: { menuMesa.visible = false; menuIcone.visible = false }
                    onMenuFundo: (x, y) => { menuMesa.x = Math.min(x, fundo.width - menuMesa.width - 6); menuMesa.y = Math.min(y, fundo.height - menuMesa.height - 6); menuMesa.visible = true }
                    onMenuItem: (x, y) => { menuIcone.x = Math.min(x, fundo.width - menuIcone.width - 6); menuIcone.y = Math.min(y, fundo.height - menuIcone.height - 6); menuIcone.visible = true }
                }
                MenuMesa {
                    id: menuMesa; visible: false; tw: tela.largura; th: tela.altura
                    temColar: Estado.arqClip.cams.length > 0
                    onColar: Estado.colarArquivos(Estado.pastaMesa)
                    onNovaPasta: mesaIcones.novaPasta()
                    onNovoTexto: mesaIcones.novoTexto()
                }
                MenuMesa {
                    id: menuIcone; visible: false; tw: tela.largura; th: tela.altura
                    readonly property var sel: mesaIcones.selecionados()
                    readonly property bool soFixos: sel.every(c => c.indexOf("sug:") === 0)
                    itens: [
                        ["Abrir", "open", () => mesaIcones.abrirSelecionados()],
                        ...(sel.length === 1 && sel[0] === "sug:lixeira" ? [["Esvaziar lixeira", "del", () => mesaIcones.esvaziarLixeira()]] : []),
                        ...(sel.length === 1 && /\.(png|jpe?g|webp)$/i.test(sel[0]) ? [["Usar como wallpaper", "img", () => Estado.usarComoWallpaper(sel[0], (menuIcone.x + 20) / tela.largura, (menuIcone.y + 20) / tela.altura)]] : []),
                        ["Renomear", "ren", () => mesaIcones.renomear(), sel.length === 1 && !soFixos],
                        ["Mover pra lixeira", "del", () => mesaIcones.paraLixeira(), !soFixos],
                        ["Recortar", "cut", () => Estado.copiarArquivos(sel.filter(c => c.indexOf("sug:") !== 0), true), !soFixos],
                        ["Copiar", "copy", () => Estado.copiarArquivos(sel.filter(c => c.indexOf("sug:") !== 0), false), !soFixos],
                        ["Abrir a pasta no explorador", "tab", () => Estado.abrirExplorador(Estado.pastaMesa)]
                    ]
                }
            }

            // ---------- layouts de janela (arrastar pro topo ou Meta+Z) ----------
            PanelWindow {
                id: jLayouts
                screen: tela.modelData
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "sug-layouts"
                WlrLayershell.keyboardFocus: layouts.querTeclado ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
                color: "transparent"
                visible: layouts.modo !== "" || layouts.painelItem.visible
                // no arrasto a camada não pega o mouse (o KWin é quem está movendo a janela)
                mask: Region { item: layouts.querMouse ? layouts : semClique }
                BackgroundEffect.blurRegion: Region { item: layouts.painelItem.visible ? layouts.painelItem : null; radius: Tema.raio }
                Item { id: semClique; width: 0; height: 0 }
                Layouts {
                    id: layouts
                    anchors.fill: parent
                    telaX: tela.modelData.x || 0
                    telaY: tela.modelData.y || 0
                }
            }

            // ---------- widgets (arraste pra mudar de lugar; botão direito tira da área de trabalho) ----------
            PanelWindow {
                id: jRelogio
                screen: tela.modelData
                readonly property string nome: "relogio"
                visible: tela.ehPrincipal && !!Estado.cfg.widgets.relogio
                // a janela cobre a tela toda, mas só recebe clique em cima do widget (máscara);
                // arrastar só move o widget dentro dela, sem a janela mudar de tamanho: nada de pulo nem piscada
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Bottom
                WlrLayershell.namespace: "sug-widget"
                color: "transparent"
                mask: Region { item: caixa_relogio }
                property point pos: Estado.posWidget(nome, tela.largura - 300 - Math.round(0.03 * (tela.largura - 300 - 16) + 8), Math.round(0.05 * (tela.altura - Tema.barh - 20 - 132 - 16) + 8))
                Item {
                    id: caixa_relogio
                    x: jRelogio.pos.x; y: jRelogio.pos.y
                    width: 300; height: 132
                    ArrastaWidget { janela: jRelogio; largura: tela.largura; altura: tela.altura; larguraW: 300; alturaW: 132 }
                    WidgetRelogio { anchors.fill: parent }
                }
            }
            PanelWindow {
                id: jMusica
                screen: tela.modelData
                readonly property string nome: "musica"
                visible: tela.ehPrincipal && !!Estado.cfg.widgets.musica
                // a janela cobre a tela toda, mas só recebe clique em cima do widget (máscara);
                // arrastar só move o widget dentro dela, sem a janela mudar de tamanho: nada de pulo nem piscada
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Bottom
                WlrLayershell.namespace: "sug-widget"
                color: "transparent"
                mask: Region { item: caixa_musica }
                property point pos: Estado.posWidget(nome, tela.largura - 340 - Math.round(0.03 * (tela.largura - 340 - 16) + 8), Math.round(0.36 * (tela.altura - Tema.barh - 20 - 186 - 16) + 8))
                BackgroundEffect.blurRegion: Region { item: wMusica; radius: Tema.raio }
                Item {
                    id: caixa_musica
                    x: jMusica.pos.x; y: jMusica.pos.y
                    width: 340; height: 186
                    ArrastaWidget { janela: jMusica; largura: tela.largura; altura: tela.altura; larguraW: 340; alturaW: 186 }
                    WidgetMusica { id: wMusica; anchors.fill: parent; gx: jMusica.pos.x; gy: jMusica.pos.y; tw: tela.largura; th: tela.altura }
                }
            }
            PanelWindow {
                id: jUso
                screen: tela.modelData
                readonly property string nome: "uso"
                visible: tela.ehPrincipal && !!Estado.cfg.widgets.uso
                // a janela cobre a tela toda, mas só recebe clique em cima do widget (máscara);
                // arrastar só move o widget dentro dela, sem a janela mudar de tamanho: nada de pulo nem piscada
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Bottom
                WlrLayershell.namespace: "sug-widget"
                color: "transparent"
                mask: Region { item: caixa_uso }
                property point pos: Estado.posWidget(nome, tela.largura - 280 - Math.round(0.03 * (tela.largura - 280 - 16) + 8), Math.round(0.68 * (tela.altura - Tema.barh - 20 - 150 - 16) + 8))
                BackgroundEffect.blurRegion: Region { item: wUso; radius: Tema.raio }
                Item {
                    id: caixa_uso
                    x: jUso.pos.x; y: jUso.pos.y
                    width: 280; height: 150
                    ArrastaWidget { janela: jUso; largura: tela.largura; altura: tela.altura; larguraW: 280; alturaW: 150 }
                    WidgetUso { id: wUso; anchors.fill: parent; gx: jUso.pos.x; gy: jUso.pos.y; tw: tela.largura; th: tela.altura }
                }
            }

            PanelWindow {
                id: jNota
                screen: tela.modelData
                readonly property string nome: "nota"
                visible: tela.ehPrincipal && !!Estado.cfg.widgets.nota
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Bottom
                WlrLayershell.namespace: "sug-widget"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
                color: "transparent"
                mask: Region { item: caixa_nota }
                property point pos: Estado.posWidget(nome, Math.round(0.04 * (tela.largura - 240 - 16) + 8) + 120, Math.round(0.55 * (tela.altura - Tema.barh - 20 - 210 - 16) + 8))
                Item {
                    id: caixa_nota
                    x: jNota.pos.x; y: jNota.pos.y
                    width: 240; height: 210
                    ArrastaWidget { janela: jNota; largura: tela.largura; altura: tela.altura; larguraW: 240; alturaW: 210 }
                    WidgetNota { anchors.fill: parent }
                }
            }

            // ---------- barra ----------
            PanelWindow {
                id: jBarra
                screen: tela.modelData
                anchors { bottom: true; left: true; right: true }
                readonly property int folga: Estado.cfg.barra === "colada" ? 0 : 10
                margins { left: jBarra.folga; right: jBarra.folga; bottom: jBarra.folga }
                exclusiveZone: Tema.barh + jBarra.folga
                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.namespace: "sug-barra"
                implicitHeight: Tema.barh
                color: "transparent"
                BackgroundEffect.blurRegion: Region { item: conteudoBarra.ilhas ? null : conteudoBarra; radius: conteudoBarra.raioBarra; Region { item: conteudoBarra.ilhas ? conteudoBarra.ilhaEsq : null; radius: conteudoBarra.raioBarra } Region { item: conteudoBarra.ilhas ? conteudoBarra.ilhaMeio : null; radius: conteudoBarra.raioBarra } Region { item: conteudoBarra.ilhas ? conteudoBarra.ilhaDir : null; radius: conteudoBarra.raioBarra } }
                BarraConteudo {
                    id: conteudoBarra
                    anchors.fill: parent
                    telaW: tela.largura; telaH: tela.altura
                    gx: jBarra.folga; gy: tela.altura - jBarra.folga - Tema.barh
                    janela: jBarra
                }
            }
        }
    }

    // ---------- menu iniciar ----------
    PanelWindow {
        id: jMenu
        screen: raiz.principal
        visible: Estado.menuAberto || fechaMenu.running
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        MouseArea { anchors.fill: parent; onClicked: Estado.menuAberto = false }
        BackgroundEffect.blurRegion: Region { item: painel; radius: Tema.raio * 1.1 }
        MenuPainel {
            id: painel
            width: Math.min(560, jMenu.width - 20)
            height: Math.min(660, jMenu.height - Tema.barh - 34)
            x: Math.round((jMenu.width - width) / 2)
            y: jMenu.height - Tema.barh - 20 - height
            gx: x; gy: y; tw: jMenu.width; th: jMenu.height
            focus: true
            onFechar: Estado.menuAberto = false
            transform: Translate { id: sobe; y: 16 }
            opacity: 0
            scale: 0.98
            MouseArea { anchors.fill: parent; z: -1 }   // clique dentro do menu não fecha
        }
        Connections {
            target: Estado
            function onMenuAbertoChanged() {
                if (Estado.menuAberto) { fechaMenu.stop(); painel.limpar(); abreMenu.restart() }
                else { abreMenu.stop(); fechaMenu.restart() }
            }
        }
        ParallelAnimation {
            id: abreMenu
            NumberAnimation { target: painel; property: "opacity"; from: 0; to: 1; duration: 380 * Tema.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
            NumberAnimation { target: sobe; property: "y"; from: 16; to: 0; duration: 380 * Tema.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
            NumberAnimation { target: painel; property: "scale"; from: 0.98; to: 1; duration: 380 * Tema.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
        }
        ParallelAnimation {
            id: fechaMenu
            NumberAnimation { target: painel; property: "opacity"; to: 0; duration: 140 }
            NumberAnimation { target: sobe; property: "y"; to: 10; duration: 140 }
        }
    }

    // ---------- carrossel ----------
    PanelWindow {
        id: jCarrossel
        screen: raiz.principal
        visible: vista.animando
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-carrossel"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        CarrosselVista { id: vista; anchors.fill: parent; aberto: Estado.carrosselAberto }
    }

    // ---------- prévia das janelas ao passar o mouse num ícone da barra ----------
    PanelWindow {
        id: jDica
        screen: raiz.principal
        visible: surgeDica.ativo
        anchors { bottom: true; left: true }
        readonly property real largura: raiz.principal ? raiz.principal.width : 1920
        margins {
            bottom: (Estado.cfg.barra === "colada" ? 0 : 10) + Tema.barh + 8
            left: Estado.dica ? Math.round(Math.max(8, Math.min(jDica.largura - dica.implicitWidth - 8, Estado.dica.x - dica.implicitWidth / 2))) : 0
        }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-dica"
        implicitWidth: dica.implicitWidth
        implicitHeight: dica.implicitHeight
        color: "transparent"
        BackgroundEffect.blurRegion: Region { item: dica; radius: Tema.raio * 0.9 }
        Surge { id: surgeDica; alvo: dica; aberto: !!Estado.dica && !Estado.menuApp; desce: 8 }
        DicaApp {
            id: dica
            anchors.fill: parent
            grupo: Estado.dica ? Estado.dica.grupo : null
            gx: jDica.margins.left
            gy: (raiz.principal ? raiz.principal.height : 1080) - jDica.margins.bottom - implicitHeight
            tw: jDica.largura
            th: raiz.principal ? raiz.principal.height : 1080
        }
    }

    // ---------- menu do botão direito nos ícones da barra ----------
    PanelWindow {
        id: jMenuApp
        screen: raiz.principal
        visible: surgeMenuApp.ativo
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-menu-app"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        color: "transparent"
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: Estado.menuApp = null }
        BackgroundEffect.blurRegion: Region { item: menuApp; radius: Tema.raio * 0.8 }
        Surge { id: surgeMenuApp; alvo: menuApp; aberto: !!Estado.menuApp; desce: 10 }
        MenuApp {
            id: menuApp
            grupo: Estado.menuApp ? Estado.menuApp.grupo : null
            width: implicitWidth
            height: implicitHeight
            x: Estado.menuApp ? Math.round(Math.max(8, Math.min(jMenuApp.width - width - 8, Estado.menuApp.x - width / 2))) : 0
            y: jMenuApp.height - (Estado.cfg.barra === "colada" ? 0 : 10) - Tema.barh - 8 - height
            gx: x; gy: y; tw: jMenuApp.width; th: jMenuApp.height
            onFechar: Estado.menuApp = null
            MouseArea { anchors.fill: parent; z: -1; acceptedButtons: Qt.LeftButton | Qt.RightButton }
            focus: true
            Keys.onEscapePressed: Estado.menuApp = null
        }
    }

    // ---------- ajustes rápidos e central de notificações (clicando na rede/volume ou no relógio) ----------
    PanelWindow {
        id: jPainel
        screen: raiz.principal
        visible: surgeRapido.ativo || surgeCentral.ativo
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-painel"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        color: "transparent"
        MouseArea { anchors.fill: parent; onClicked: Estado.painel = "" }
        BackgroundEffect.blurRegion: Region { item: Estado.painel === "rapidos" ? rapido : centralNotif; radius: Tema.raio * 1.1 }
        Surge { id: surgeRapido; alvo: rapido; aberto: Estado.painel === "rapidos" }
        Surge { id: surgeCentral; alvo: centralNotif; aberto: Estado.painel === "central" }
        PainelRapido {
            id: rapido
            visible: surgeRapido.ativo
            width: Math.min(380, jPainel.width - 20)
            height: implicitHeight
            x: jPainel.width - width - 10
            y: jPainel.height - Tema.barh - 20 - height
            gx: x; gy: y; tw: jPainel.width; th: jPainel.height
            MouseArea { anchors.fill: parent; z: -1 }
        }
        PainelCentral {
            id: centralNotif
            visible: surgeCentral.ativo
            width: Math.min(380, jPainel.width - 20)
            height: Math.min(820, jPainel.height - Tema.barh - 34)
            x: jPainel.width - width - 10
            y: jPainel.height - Tema.barh - 20 - height
            gx: x; gy: y; tw: jPainel.width; th: jPainel.height
            MouseArea { anchors.fill: parent; z: -1 }
            focus: true
            Keys.onEscapePressed: Estado.painel = ""
        }
    }

    // ---------- área de transferência (Win+V) ----------
    PanelWindow {
        id: jArea
        screen: raiz.principal
        visible: surgeArea.ativo
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-area"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        MouseArea { anchors.fill: parent; onClicked: Estado.areaAberta = false }
        BackgroundEffect.blurRegion: Region { item: painelArea; radius: Tema.raio * 1.1 }
        Surge { id: surgeArea; alvo: painelArea; aberto: Estado.areaAberta }
        AreaPainel {
            id: painelArea
            width: Math.min(380, jArea.width - 20)
            height: Math.min(520, jArea.height - Tema.barh - 34)
            x: jArea.width - width - 10
            y: jArea.height - Tema.barh - 20 - height
            gx: x; gy: y; tw: jArea.width; th: jArea.height
            focus: true
            Keys.onEscapePressed: Estado.areaAberta = false
            MouseArea { anchors.fill: parent; z: -1 }
        }
    }

    // ---------- Ajustes do SUG (janela normal, com a borda de vidro do KWin) ----------
    FloatingWindow {
        id: jAjustes
        visible: Estado.ajustesAberto
        title: "Ajustes do SUG"
        implicitWidth: 900
        implicitHeight: 640
        color: "transparent"
        onVisibleChanged: if (!visible && Estado.ajustesAberto) Estado.ajustesAberto = false
        BackgroundEffect.blurRegion: Region { item: painelAjustes }
        AjustesPainel { id: painelAjustes; anchors.fill: parent }
    }

    // ---------- bloco de notas (uma janela por nota) ----------
    Instantiator {
        model: Estado.notas
        delegate: FloatingWindow {
            id: jNota
            required property var modelData
            visible: true
            title: bloco.titulo
            implicitWidth: 620
            implicitHeight: 460
            color: "transparent"
            onVisibleChanged: if (!visible) Estado.fecharNota(modelData.id)
            BackgroundEffect.blurRegion: Region { item: bloco }
            BlocoNotas { id: bloco; anchors.fill: parent; caminho: jNota.modelData.caminho; onFecharPedido: Estado.fecharNota(jNota.modelData.id) }
        }
    }

    // ---------- explorador de arquivos (uma janela por pasta aberta) ----------
    Instantiator {
        model: Estado.exploradores
        delegate: FloatingWindow {
            id: jEx
            required property var modelData
            visible: true
            title: explorador.titulo
            implicitWidth: 980
            implicitHeight: 590
            color: "transparent"
            onVisibleChanged: if (!visible) Estado.fecharExplorador(modelData.id)
            BackgroundEffect.blurRegion: Region { item: explorador }
            Explorador { id: explorador; anchors.fill: parent; pasta: jEx.modelData.pasta; onFecharPedido: Estado.fecharExplorador(jEx.modelData.id) }
        }
    }
    // ---------- visualizador de imagens ----------
    Instantiator {
        model: Estado.visualizadores
        delegate: FloatingWindow {
            id: jImg
            required property var modelData
            visible: true
            title: visual.titulo
            implicitWidth: 900
            implicitHeight: 620
            color: "transparent"
            onVisibleChanged: if (!visible) Estado.fecharImagem(modelData.id)
            BackgroundEffect.blurRegion: Region { item: visual }
            Imagens { id: visual; anchors.fill: parent; arquivo: jImg.modelData.arquivo; onFecharPedido: Estado.fecharImagem(jImg.modelData.id) }
        }
    }
    // ---------- gerenciador de tarefas ----------
    Instantiator {
        model: Estado.tarefasAberto ? 1 : 0
        delegate: FloatingWindow {
            id: jTarefas
            visible: true
            title: tarefas.titulo
            implicitWidth: 720
            implicitHeight: 540
            color: "transparent"
            onVisibleChanged: if (!visible) Estado.tarefasAberto = false
            BackgroundEffect.blurRegion: Region { item: tarefas }
            Tarefas { id: tarefas; anchors.fill: parent; onFecharPedido: Estado.tarefasAberto = false }
        }
    }

    // ---------- boas-vindas (primeiro uso) ----------
    PanelWindow {
        id: jBoasVindas
        screen: raiz.principal
        visible: surgeBV.ativo
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-boas-vindas"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        Surge { id: surgeBV; alvo: boasVindas; aberto: Estado.carregou && !Estado.cfg.boasVindas; desce: 20 }
        BoasVindas {
            id: boasVindas
            anchors.fill: parent
            visible: surgeBV.ativo
            onVisibleChanged: if (visible) { passo = 0; forceActiveFocus() }
            onTerminou: Estado.ajustar({ boasVindas: true })
        }
    }

    // ---------- proteção de tela ----------
    Loader { id: ocioso; source: "Ocioso.qml"; onLoaded: item.minutos = Qt.binding(() => Estado.cfg.protecao) }
    PanelWindow {
        id: jProtecao
        screen: raiz.principal
        readonly property bool ligada: !!ocioso.item && ocioso.item.parado && Estado.cfg.protecao > 0 && !Estado.carrosselAberto
        visible: ligada || saiProtecao.running
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-protecao"
        color: "transparent"
        Protecao { id: protecao; anchors.fill: parent; opacity: 0 }
        onLigadaChanged: { if (ligada) { saiProtecao.stop(); entraProtecao.restart() } else { entraProtecao.stop(); saiProtecao.restart() } }
        NumberAnimation { id: entraProtecao; target: protecao; property: "opacity"; to: 1; duration: 1200 }
        NumberAnimation { id: saiProtecao; target: protecao; property: "opacity"; to: 0; duration: 450 }
    }

    // ---------- notificações ----------
    PanelWindow {
        id: jAvisos
        screen: raiz.principal
        visible: avisos.quantos > 0
        anchors { bottom: true; right: true }
        margins { right: 12; bottom: 12 }
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sug-avisos"
        implicitWidth: 340
        implicitHeight: Math.max(1, avisos.height)
        color: "transparent"
        Avisos {
            id: avisos
            tw: raiz.principal ? raiz.principal.width : 1920
            th: raiz.principal ? raiz.principal.height : 1080
            gx: tw - 12 - 340
            gy: th - Tema.barh - 22 - height
        }
    }

    Component.onCompleted: temaDoWall()
}
