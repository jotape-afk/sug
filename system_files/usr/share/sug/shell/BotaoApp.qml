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
    signal menu()
    signal entrou()
    signal saiu()
    property bool reordenavel: false
    signal arrastou(real dx)            // está sendo arrastado pro lado
    signal soltou(real dx)              // soltou depois de arrastar
    property real arrasto: 0            // quanto este ícone foi arrastado
    property real desloc: 0             // quanto ele abre espaço pra outro que está sendo arrastado
    property bool animarDesloc: true
    property bool assentando: false
    function assentar(x) { assentando = true; arrasto = x }
    function zerar() { assentando = false; arrasto = 0 }
    Behavior on desloc { enabled: b.animarDesloc; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on arrasto { enabled: b.assentando; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
    z: arrasto !== 0 || ma.movendo ? 10 : 0
    transform: Translate { x: b.arrasto + b.desloc }
    width: 44; height: 44

    Rectangle {
        anchors.fill: parent
        radius: Tema.raio * 0.55
        color: (ma.containsMouse || b.focada || b.aberto) ? (Tema.y2k ? Qt.rgba(1, 1, 1, 0.22) : Tema.hov) : "transparent"
        Behavior on color { ColorAnimation { duration: 140 } }
    }
    Item {
        id: ic
        anchors.centerIn: parent
        width: b.glifo ? 22 : 30; height: width
        transform: Translate { y: ma.containsMouse && !ma.pressed ? -2 : 0; Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } } }
        scale: ma.pressed ? 0.9 : ma.containsMouse ? 1.07 : 1
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } }
        Image {
            anchors.fill: parent
            visible: !b.glifo
            source: b.iniciar ? Tema.iconeSug("start") : b.icone
            sourceSize: Qt.size(64, 64)
            smooth: true
            asynchronous: true
        }
        Glifo { anchors.fill: parent; visible: b.glifo !== ""; nome: b.glifo; cor: Tema.inkBarra }
    }
    // tracinho: aberto (curto, cinza) / em foco (comprido, cor do tema)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        height: 3; radius: 2
        visible: b.rodando
        width: b.focada ? 20 : 6
        color: Tema.y2k ? Tema.onacc : b.focada ? Tema.acc : Tema.mut
        Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        property real x0: 0
        property bool movendo: false
        onEntered: b.entrou()
        onExited: b.saiu()
        onPressed: (m) => { x0 = m.x; movendo = false }
        onPositionChanged: (m) => {
            if (!pressed || !b.reordenavel || !(m.buttons & Qt.LeftButton)) return
            const dx = m.x - x0
            if (!movendo && Math.abs(dx) > 8) { movendo = true; b.saiu() }
            if (movendo) { b.assentando = false; b.arrasto = dx; b.arrastou(dx) }
        }
        onReleased: (m) => {
            if (movendo) { movendo = false; b.soltou(b.arrasto) }
        }
        onClicked: (m) => {
            if (b.arrasto !== 0) return
            if (m.button === Qt.MiddleButton) b.fechar()
            else if (m.button === Qt.RightButton) b.menu()
            else b.clicado()
        }
        property real acc: 0
        onWheel: (w) => { acc += w.angleDelta.y; if (Math.abs(acc) >= 120) { b.roda(acc < 0 ? 1 : -1, b.x + b.width / 2); acc = 0 } }
    }
}
