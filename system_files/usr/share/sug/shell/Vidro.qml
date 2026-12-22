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

    Item {
        id: fonte
        anchors.fill: parent
        visible: false
        layer.enabled: true
        clip: true
        Image {
            x: -v.gx; y: -v.gy
            width: v.tw; height: v.th
            source: Estado.wallUrl
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(Math.max(1, Math.round(v.tw / 4)), Math.max(1, Math.round(v.th / 4)))
            asynchronous: true
            smooth: true
        }
    }
    Rectangle { id: forma; anchors.fill: parent; radius: v.raio; visible: false; layer.enabled: true }
    MultiEffect {
        anchors.fill: parent
        source: fonte
        blurEnabled: true
        blur: 1.0
        blurMax: 32
        autoPaddingEnabled: false
        saturation: 0.5
        brightness: -0.2
        maskEnabled: true
        maskSource: forma
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
    Rectangle {
        anchors.fill: parent
        radius: v.raio
        color: Tema.vidro(v.opacidade)
        border.width: v.borda ? 1 : 0
        border.color: Tema.linha
    }
}
