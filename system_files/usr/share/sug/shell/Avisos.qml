// Notificações do protótipo: cartões de vidro no canto de baixo à direita, somem sozinhos.
import QtQuick
import Quickshell.Services.Notifications

Column {
    id: c
    width: 340
    spacing: 8
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    property bool naoPerturbe: false
    readonly property int quantos: servidor.trackedNotifications.values.length

    NotificationServer {
        id: servidor
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        onNotification: (n) => {
            Estado.guardarAviso(n)
            if (Estado.cfg.naoPerturbe) return
            n.tracked = true
            // no máximo 3 na tela, como no protótipo
            const L = servidor.trackedNotifications.values
            for (let i = 0; i < L.length - 3; i++) L[i].expire()
        }
    }

    Repeater {
        model: servidor.trackedNotifications
        delegate: Item {
            id: card
            required property var modelData
            readonly property var notif: modelData
            readonly property string titulo: notif.summary || notif.appName || ""
            readonly property string corpo: notif.body || ""
            readonly property string icone: notif.image || notif.appIcon || ""
            width: c.width
            height: conteudo.implicitHeight + 24
            opacity: 0
            transform: Translate { id: tr; y: 16 }
            Component.onCompleted: entra.start()
            ParallelAnimation {
                id: entra
                NumberAnimation { target: card; property: "opacity"; to: 1; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
                NumberAnimation { target: tr; property: "y"; to: 0; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.curva }
            }
            Timer { running: true; interval: card.notif && card.notif.actions && card.notif.actions.length ? 7000 : 4200; onTriggered: if (card.notif) card.notif.expire() }
            function sair() { if (card.notif) card.notif.dismiss() }
            Vidro { anchors.fill: parent; gx: c.gx; gy: c.gy + card.y; tw: c.tw; th: c.th }
            Row {
                id: conteudo
                x: 14; y: 12
                width: parent.width - 28
                spacing: 12
                Image {
                    visible: card.icone !== ""
                    source: card.icone.startsWith("/") ? "file://" + card.icone : card.icone.indexOf(":") > 0 ? card.icone : (card.icone ? "image://icon/" + card.icone : "")
                    width: 32; height: 32; sourceSize: Qt.size(64, 64)
                    anchors.verticalCenter: parent.verticalCenter
                }
                Column {
                    width: parent.width - (card.icone !== "" ? 44 : 0) - (acao.visible ? acao.width + 12 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    Text { width: parent.width; text: card.titulo; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Text { width: parent.width; visible: text !== ""; text: card.corpo; textFormat: Text.StyledText; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight }
                }
                Botao {
                    id: acao
                    readonly property var a: card.notif && card.notif.actions && card.notif.actions.length ? card.notif.actions[0] : null
                    visible: !!a
                    anchors.verticalCenter: parent.verticalCenter
                    destaque: true
                    texto: a ? a.text : ""
                    implicitHeight: 32
                    onClicado: { if (a) a.invoke(); card.sair() }
                }
            }
            MouseArea { anchors.fill: parent; z: -1; onClicked: card.sair() }
        }
    }
}
