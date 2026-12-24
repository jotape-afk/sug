// Avisa quando o PC fica parado (sem mouse e teclado). Separado num arquivo porque o IdleMonitor
// só existe no Quickshell 0.3+: se não existir, só a proteção de tela fica desligada.
import QtQuick
import Quickshell.Wayland

Item {
    property real minutos: 10
    readonly property bool parado: mon.isIdle
    IdleMonitor {
        id: mon
        enabled: parent.minutos > 0
        timeout: Math.max(1, parent.minutos) * 60
        respectInhibitors: true      // vídeo e jogo em tela cheia seguram a proteção de tela
    }
}
