// Entrada e saída dos painéis (sobe um pouco e aparece; ao fechar, some rápido), como no protótipo.
// A janela do painel fica visível enquanto "ativo" for verdadeiro, então a saída também anima.
import QtQuick

Item {
    id: s
    property Item alvo
    property bool aberto: false
    property real desce: 14
    readonly property bool ativo: aberto || sai.running
    visible: false
    width: 0; height: 0
    Translate { id: tr }
    Component.onCompleted: { if (alvo) { alvo.transform = [tr]; alvo.opacity = aberto ? 1 : 0 } }
    onAbertoChanged: {
        if (!alvo) return
        if (aberto) { sai.stop(); entra.restart() } else { entra.stop(); sai.restart() }
    }
    ParallelAnimation {
        id: entra
        NumberAnimation { target: s.alvo; property: "opacity"; from: 0; to: 1; duration: 240 * Tema.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
        NumberAnimation { target: tr; property: "y"; from: s.desce; to: 0; duration: 340 * Tema.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
        NumberAnimation { target: s.alvo; property: "scale"; from: 0.98; to: 1; duration: 340 * Tema.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
    }
    ParallelAnimation {
        id: sai
        NumberAnimation { target: s.alvo; property: "opacity"; to: 0; duration: 130 }
        NumberAnimation { target: tr; property: "y"; to: s.desce * 0.5; duration: 130 }
    }
}
