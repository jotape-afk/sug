// Alt+Tab do SUG, igual ao do protótipo: a tela escurece um pouco e as janelas aparecem em grade, cada uma
// com ícone, nome e a miniatura de verdade. A janela escolhida fica com a borda na cor do tema.
// As cores vêm de ~/.config/sug/alttab.qml (o SUG reescreve quando o wallpaper ou os Ajustes mudam).
import QtQuick
import QtQuick.Window
import QtCore
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

KWin.TabBoxSwitcher {
    id: tabBox
    property int vez: 0
    onVisibleChanged: if (visible) vez++

    Instantiator {
        active: tabBox.visible
        delegate: Window {
            id: janela
            visible: true
            flags: Qt.ToolTip | Qt.X11BypassWindowManagerHint | Qt.FramelessWindowHint
            color: "transparent"
            x: tabBox.screenGeometry.x
            y: tabBox.screenGeometry.y
            width: tabBox.screenGeometry.width
            height: tabBox.screenGeometry.height

            Item {
                id: raiz
                anchors.fill: parent
                focus: true

                // cores do SUG (com reserva, se o arquivo ainda não existir)
                Loader {
                    id: arqCores
                    source: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/sug/alttab.qml?v=" + tabBox.vez
                }
                Item {
                    id: padrao
                    property color acc: "#86bfe0"
                    property color onacc: "#0c1a24"
                    property color pnl: "#10181f"
                    property color ink: "#f3f7fa"
                    property color mut: Qt.rgba(0.953, 0.969, 0.98, 0.7)
                    property color hov: Qt.rgba(1, 1, 1, 0.1)
                    property color linha: Qt.rgba(1, 1, 1, 0.13)
                    property real pa: 0.84
                    property real raio: 14
                    property bool y2k: false
                }
                readonly property var c: arqCores.status === Loader.Ready && arqCores.item ? arqCores.item : padrao

                // fundo escurecido; clicar fora fecha
                Rectangle {
                    anchors.fill: parent
                    color: "black"
                    opacity: 0
                    Component.onCompleted: opacity = 0.25
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
                MouseArea { anchors.fill: parent; onClicked: tabBox.visible = false }

                readonly property int cartaoL: 270
                readonly property int cartaoA: 206
                readonly property int espaco: 10
                readonly property int colunas: Math.max(1, Math.min(lista.count, Math.floor((width * 0.9 - 28 + espaco) / (cartaoL + espaco))))

                Rectangle {
                    id: painel
                    anchors.centerIn: parent
                    width: grade.width + 28
                    height: Math.min(grade.height + 28, raiz.height * 0.85)
                    radius: raiz.c.raio * 1.3
                    color: Qt.rgba(raiz.c.pnl.r, raiz.c.pnl.g, raiz.c.pnl.b, Math.min(1, raiz.c.pa + 0.12))
                    border.width: 1
                    border.color: raiz.c.y2k ? Qt.rgba(0, 0, 0, 0.35) : raiz.c.linha
                    clip: true
                    visible: lista.count > 0
                    opacity: 0; scale: 0.96
                    Component.onCompleted: { opacity = 1; scale = 1 }
                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    // brilho do Anos 2000
                    Rectangle {
                        visible: raiz.c.y2k
                        x: 1; y: 1; width: parent.width - 2; height: 1
                        color: Qt.rgba(1, 1, 1, 0.75)
                    }
                    Flickable {
                        id: rolagem
                        anchors.fill: parent
                        anchors.margins: 14
                        contentWidth: grade.width
                        contentHeight: grade.height
                        interactive: contentHeight > height
                        Behavior on contentY { NumberAnimation { duration: 140 } }
                        Grid {
                            id: grade
                            columns: raiz.colunas
                            spacing: raiz.espaco
                            Repeater {
                                id: lista
                                model: tabBox.model
                                delegate: Rectangle {
                                    id: cartao
                                    required property int index
                                    required property string caption
                                    required property var windowId
                                    required property var icon
                                    required property bool minimized
                                    required property bool closeable
                                    readonly property bool atual: index === tabBox.currentIndex
                                    width: raiz.cartaoL; height: raiz.cartaoA
                                    radius: raiz.c.raio * 0.8
                                    color: atual || area.containsMouse ? raiz.c.hov : "transparent"
                                    border.width: 2
                                    border.color: atual ? raiz.c.acc : "transparent"
                                    Behavior on border.color { ColorAnimation { duration: 120 } }
                                    Row {
                                        id: cabeca
                                        x: 10; y: 8
                                        width: parent.width - 20
                                        spacing: 8
                                        Kirigami.Icon { source: cartao.icon; width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter }
                                        Text {
                                            width: parent.width - 30
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: cartao.caption + (cartao.minimized ? " (minimizada)" : "")
                                            color: raiz.c.ink
                                            font.family: "M PLUS 1"; font.pixelSize: 13
                                            elide: Text.ElideRight
                                        }
                                    }
                                    Item {
                                        id: caixaMini
                                        x: 10; y: 38
                                        width: 250; height: 160
                                        KWin.WindowThumbnail {
                                            anchors.fill: parent
                                            wId: cartao.windowId
                                            opacity: cartao.minimized ? 0.55 : 1
                                        }
                                    }
                                    MouseArea {
                                        id: area
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: tabBox.model.activate(cartao.index)
                                    }
                                    // fechar a janela (aparece com o mouse em cima)
                                    Rectangle {
                                        visible: cartao.closeable && (area.containsMouse || fechar.containsMouse)
                                        anchors { right: parent.right; top: parent.top; margins: 6 }
                                        width: 24; height: 24; radius: 12
                                        color: fechar.containsMouse ? "#e5484d" : Qt.rgba(0, 0, 0, 0.45)
                                        Text { anchors.centerIn: parent; text: "✕"; color: "white"; font.pixelSize: 12 }
                                        MouseArea { id: fechar; anchors.fill: parent; hoverEnabled: true; onClicked: tabBox.model.close(cartao.index) }
                                    }
                                }
                            }
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent
                    visible: lista.count === 0
                    text: "Nenhuma janela aberta"
                    color: "white"
                    font.family: "M PLUS 1"; font.pixelSize: 16
                }

                // mantém a janela escolhida à vista quando a grade não cabe na tela
                Connections {
                    target: tabBox
                    function onCurrentIndexChanged() {
                        const it = lista.itemAt(tabBox.currentIndex)
                        if (!it || rolagem.contentHeight <= rolagem.height) return
                        rolagem.contentY = Math.max(0, Math.min(rolagem.contentHeight - rolagem.height, it.y - (rolagem.height - it.height) / 2))
                    }
                }

                Keys.onPressed: (e) => {
                    const n = lista.count
                    if (!n) return
                    let i = tabBox.currentIndex
                    if (e.key === Qt.Key_Left) i = (i - 1 + n) % n
                    else if (e.key === Qt.Key_Right) i = (i + 1) % n
                    else if (e.key === Qt.Key_Up) i = Math.max(0, i - raiz.colunas)
                    else if (e.key === Qt.Key_Down) i = Math.min(n - 1, i + raiz.colunas)
                    else return
                    tabBox.currentIndex = i
                    e.accepted = true
                }
            }
            onSceneGraphError: () => {}
        }
    }
}
