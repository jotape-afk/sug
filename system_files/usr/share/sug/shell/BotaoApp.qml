// Botão de app da barra (44×44): o ícone sobe um pouco no mouse e tem o tracinho de "aberto".
import QtQuick

Item {
    id: b
    property url icone
    property string glifo: ""
    property bool iniciar: false
    property bool rodando: false
    property bool focada: false
    property bool aberto: false
    property string dica: ""
    signal clicado()
    signal fechar()
    signal roda(int d, real x)
    width: 44; height: 44

    Rectangle {
        anchors.fill: parent
        radius: Tema.raio * 0.55
        color: (ma.containsMouse || b.focada || b.aberto) ? Tema.hov : "transparent"
        Behavior on color { ColorAnimation { duration: 140 } }
    }
    Item {
        id: ic
        anchors.centerIn: parent
        width: b.glifo ? 22 : 30; height: width
        transform: Translate { y: ma.containsMouse && !ma.pressed ? -2 : 0; Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } } }
        scale: ma.pressed ? 0.9 : ma.containsMouse ? 1.07 : 1
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } }
        // botão iniciar: pastilha da cor do tema com o poste
        Rectangle {
            visible: b.iniciar
            anchors.fill: parent
            anchors.margins: parent.width * 3 / 48
            radius: width * 14 / 42
            color: Tema.acc
            gradient: null
            Rectangle {
                anchors.fill: parent; radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.34) }
                    GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0) }
                    GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.14) }
                }
            }
        }
        Image {
            anchors.fill: parent
            visible: !b.glifo
            source: b.iniciar ? Qt.resolvedUrl("icones/poste-" + (Tema.onacc.r > 0.5 ? "claro" : "escuro") + ".svg") : b.icone
            sourceSize: Qt.size(64, 64)
            smooth: true
            asynchronous: true
        }
        Glifo { anchors.fill: parent; visible: b.glifo !== ""; nome: b.glifo }
    }
    // tracinho: aberto (curto, cinza) / em foco (comprido, cor do tema)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        height: 3; radius: 2
        visible: b.rodando
        width: b.focada ? 20 : 6
        color: b.focada ? Tema.acc : Tema.mut
        Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: (m) => m.button === Qt.MiddleButton ? b.fechar() : b.clicado()
        property real acc: 0
        onWheel: (w) => { acc += w.angleDelta.y; if (Math.abs(acc) >= 120) { b.roda(acc < 0 ? 1 : -1, b.x + b.width / 2); acc = 0 } }
    }
}
