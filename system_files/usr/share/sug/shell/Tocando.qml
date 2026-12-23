// "Tocando agora" na bandeja: play/pause e o nome da música (aparece só se algo estiver tocando ou pausado).
import QtQuick
import Quickshell.Services.Mpris

Botao {
    naBarra: true
    id: t
    readonly property var player: {
        const L = Mpris.players.values
        return L.find(p => p.isPlaying) || L[0] || null
    }
    visible: !!player && !!player.trackTitle
    implicitWidth: Math.min(190, lt.implicitWidth + 18)
    clip: true
    onClicado: if (player) player.togglePlaying()
    Row {
        id: lt
        anchors.verticalCenter: parent.verticalCenter
        x: 9
        spacing: 8
        Glifo { cor: Tema.inkBarra; nome: t.player && t.player.isPlaying ? "pause" : "play"; anchors.verticalCenter: parent.verticalCenter }
        Text {
            text: t.player ? t.player.trackTitle : ""
            color: Tema.inkBarra; font.family: Tema.fonte; font.pixelSize: 13
            width: Math.min(implicitWidth, 190 - 18 - 26)
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
