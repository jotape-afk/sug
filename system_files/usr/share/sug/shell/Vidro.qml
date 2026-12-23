// Vidro do protótipo: o wallpaper desfocado e escurecido por trás, com a cor do painel por cima
// e uma borda clara fina. (gx, gy) = onde este pedaço está na tela; (tw, th) = tamanho da tela.
import QtQuick
import QtQuick.Effects

Item {
    id: v
    property real raio: Tema.raio
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    property real opacidade: Tema.pa
    property bool borda: true
    property bool sempreImitar: false     // ex.: menu da área de trabalho, que fica na mesma camada do wallpaper

    // com desfoque de verdade o KWin desfoca o que está atrás; sem ele, o vidro desfoca o wallpaper
    readonly property bool imitar: !Estado.desfoqueReal || sempreImitar
    Item {
        id: fonte
        anchors.fill: parent
        visible: false
        layer.enabled: true
        clip: true
        Image {
            x: -v.gx; y: -v.gy
            width: v.tw; height: v.th
            source: v.imitar ? Estado.wallUrl : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(Math.max(1, Math.round(v.tw / 4)), Math.max(1, Math.round(v.th / 4)))
            asynchronous: true
            smooth: true
        }
    }
    Rectangle { id: forma; anchors.fill: parent; radius: v.raio; visible: false; layer.enabled: true }
    MultiEffect {
        anchors.fill: parent
        visible: v.imitar
        source: fonte
        blurEnabled: Tema.desfoque > 0
        blur: 1.0
        blurMax: Math.max(1, Math.round(Tema.desfoque * 1.3))
        autoPaddingEnabled: false
        saturation: 0.5
        brightness: Tema.claro ? 0.08 : -0.2
        maskEnabled: true
        maskSource: forma
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
    Rectangle {
        anchors.fill: parent
        radius: v.raio
        color: Tema.vidro(Tema.solido ? Math.max(v.opacidade, 0.96) : v.opacidade)
        border.width: v.borda ? 1 : 0
        border.color: Tema.y2k ? Qt.rgba(0, 0, 0, 0.3) : Tema.linha
    }
    // Anos 2000: brilho de plástico em cima
    Rectangle {
        visible: Tema.y2k
        x: 1; y: 1; width: parent.width - 2; height: Math.min(parent.height / 2, 26)
        radius: Math.max(0, v.raio - 1)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.55) }
            GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0) }
        }
    }
}
