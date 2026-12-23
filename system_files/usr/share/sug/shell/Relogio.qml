// Relógio da barra: hora em cima, data embaixo, alinhados à direita (como no protótipo).
import QtQuick

Botao {
    naBarra: true
    id: r
    property date agora: new Date()
    implicitWidth: col.implicitWidth + 18
    ligado: Estado.painel === "central"
    onClicado: Estado.painel = Estado.painel === "central" ? "" : "central"
    // bolinha de notificação não lida
    Rectangle { visible: Estado.avisosNaoLidos > 0; width: 8; height: 8; radius: 4; color: Tema.acc; border.width: 1; border.color: Tema.pnl; x: 4; y: 6 }
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: r.agora = new Date() }
    Column {
        id: col
        anchors.right: parent.right
        anchors.rightMargin: 9
        anchors.verticalCenter: parent.verticalCenter
        Text { anchors.right: parent.right; text: Qt.formatTime(r.agora, "hh:mm"); color: Tema.inkBarra; font.family: Tema.fonte; font.pixelSize: 13; font.features: { "tnum": 1 } }
        Text { anchors.right: parent.right; text: Qt.formatDate(r.agora, "dd/MM/yyyy"); color: Tema.inkBarra; font.family: Tema.fonte; font.pixelSize: 13; font.features: { "tnum": 1 } }
    }
}
