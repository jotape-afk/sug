// Widget de música do protótipo: capa, nome, artista, controles e as barras.
import QtQuick
import Quickshell.Services.Mpris

Item {
    id: m
    width: 340; height: 186
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    readonly property var player: { const L = Mpris.players.values; return L.find(p => p.isPlaying) || L[0] || null }
    readonly property bool tocando: !!player && player.isPlaying

    Vidro { anchors.fill: parent; gx: m.gx; gy: m.gy; tw: m.tw; th: m.th }
    Row {
        id: topo
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
        spacing: 13
        Item {
            width: 64; height: 64
            Rectangle { id: fundoCapa; anchors.fill: parent; radius: 8; color: Qt.rgba(1, 1, 1, 0.1) }
            Glifo { anchors.centerIn: parent; width: 28; height: 28; nome: "note"; visible: capa.status !== Image.Ready }
            Image { id: capa; anchors.fill: parent; source: m.player ? m.player.trackArtUrl : ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(128, 128); visible: false; layer.enabled: true; asynchronous: true }
            Rectangle { id: mc; anchors.fill: parent; radius: 8; visible: false; layer.enabled: true }
            Arredondado { anchors.fill: parent; fonte: capa; mascara: mc; visible: capa.status === Image.Ready }
        }
        Column {
            width: topo.width - 64 - topo.spacing
            spacing: 1
            Text { width: parent.width; text: m.player ? (m.player.trackTitle || "Sem título") : "Nada tocando"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.Bold; elide: Text.ElideRight }
            Text { width: parent.width; text: m.player ? (m.player.trackArtist || m.player.identity || "") : "Abra uma música no Spotify, no navegador ou no Elisa"; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13; elide: Text.ElideRight; wrapMode: m.player ? Text.NoWrap : Text.WordWrap; maximumLineCount: 2 }
            Row {
                visible: !!m.player
                topPadding: 4
                leftPadding: -6
                spacing: 2
                Botao { glifo: "prev"; implicitWidth: 34; implicitHeight: 34; tamGlifo: 16; onClicado: m.player.previous() }
                Botao { glifo: m.tocando ? "pause" : "play"; implicitWidth: 34; implicitHeight: 34; tamGlifo: 16; destaque: true; radius: 17; onClicado: m.player.togglePlaying() }
                Botao { glifo: "next"; implicitWidth: 34; implicitHeight: 34; tamGlifo: 16; onClicado: m.player.next() }
            }
        }
    }
    Barras {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; top: topo.bottom; margins: 14; topMargin: 8 }
        tocando: m.tocando
    }
}
