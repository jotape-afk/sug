// Ícone do volume. Roda do mouse muda o volume; clique do meio deixa mudo.
import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: v
    width: 18; height: 18
    readonly property var saida: Pipewire.defaultAudioSink
    readonly property bool mudo: !!saida && !!saida.audio && (saida.audio.muted || saida.audio.volume === 0)
    PwObjectTracker { objects: v.saida ? [v.saida] : [] }
    Glifo { anchors.fill: parent; nome: v.mudo ? "mute" : "vol"; cor: Tema.inkBarra }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -10
        acceptedButtons: Qt.MiddleButton
        onClicked: if (v.saida && v.saida.audio) v.saida.audio.muted = !v.saida.audio.muted
        onWheel: (w) => {
            if (!v.saida || !v.saida.audio) return
            v.saida.audio.volume = Math.max(0, Math.min(1, v.saida.audio.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
        }
    }
}
