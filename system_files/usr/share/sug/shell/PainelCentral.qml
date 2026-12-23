// Central de notificações com o calendário embaixo, como no protótipo (e no Windows 11).
import QtQuick

Item {
    id: c
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    property date agora: new Date()
    readonly property Item listaItem: nc
    readonly property Item calItem: cal
    property date mes: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
    Timer { interval: 1000; running: c.visible; repeat: true; triggeredOnStart: true; onTriggered: c.agora = new Date() }
    onVisibleChanged: if (visible) { mes = new Date(new Date().getFullYear(), new Date().getMonth(), 1); Estado.avisosNaoLidos = 0 }

    // ---------- notificações ----------
    Item {
        id: nc
        width: parent.width
        height: parent.height - cal.height - 10
        Vidro { anchors.fill: parent; raio: Tema.raio * 1.1; gx: c.gx; gy: c.gy; tw: c.tw; th: c.th }
        Row {
            id: topo
            x: 14; y: 12
            width: parent.width - 28; height: 30
            Text { width: parent.width - limpar.width; text: "Notificações"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 15; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
            Botao { id: limpar; texto: "Limpar tudo"; implicitHeight: 30; onClicado: Estado.avisos = [] }
        }
        Flickable {
            id: lista
            x: 14; y: topo.y + topo.height + 8
            width: parent.width - 28
            height: parent.height - y - dnd.height - 22
            contentHeight: itens.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: itens
                width: lista.width
                spacing: 6
                Text { visible: !Estado.avisos.length; width: parent.width; topPadding: 26; horizontalAlignment: Text.AlignHCenter; text: "Nada novo por aqui."; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13 }
                Repeater {
                    model: Estado.avisos
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: itens.width
                        height: Math.max(52, cx.implicitHeight + 18)
                        radius: Tema.raio * 0.6
                        color: Qt.rgba(Tema.ink.r, Tema.ink.g, Tema.ink.b, 0.06)
                        Image {
                            id: ic
                            x: 10; y: 10; width: 30; height: 30; sourceSize: Qt.size(60, 60)
                            source: modelData.icone ? (modelData.icone.startsWith("/") ? "file://" + modelData.icone : modelData.icone.indexOf(":") > 0 ? modelData.icone : "image://icon/" + modelData.icone) : Tema.iconeSug("start")
                        }
                        Column {
                            id: cx
                            x: 50; y: 9
                            width: parent.width - 50 - 40
                            Text { text: modelData.hora + (modelData.app ? "  ·  " + modelData.app : ""); color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12 }
                            Text { width: parent.width; text: modelData.titulo; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
                            Text { width: parent.width; visible: text !== ""; text: modelData.corpo; textFormat: Text.StyledText; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight }
                        }
                        Botao { x: parent.width - 36; y: 6; glifo: "x"; implicitWidth: 30; implicitHeight: 30; tamGlifo: 14; onClicado: { const L = Estado.avisos.slice(); L.splice(index, 1); Estado.avisos = L } }
                    }
                }
            }
        }
        Row {
            id: dnd
            x: 14; y: parent.height - height - 12
            width: parent.width - 28; height: 30
            Text { width: parent.width - 42; text: "Não perturbe"; color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
            Rectangle {
                width: 42; height: 24; radius: 12; anchors.verticalCenter: parent.verticalCenter
                readonly property bool on: !!Estado.cfg.naoPerturbe
                color: on ? Tema.acc : Tema.sel
                Behavior on color { ColorAnimation { duration: 160 } }
                Rectangle { width: 18; height: 18; radius: 9; y: 3; x: parent.on ? 21 : 3; color: "white"; Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } } }
                MouseArea { anchors.fill: parent; onClicked: Estado.ajustar({ naoPerturbe: !Estado.cfg.naoPerturbe }) }
            }
        }
    }

    // ---------- calendário ----------
    Item {
        id: cal
        y: parent.height - height
        width: parent.width
        height: 382
        Vidro { anchors.fill: parent; raio: Tema.raio * 1.1; gx: c.gx; gy: c.gy + cal.y; tw: c.tw; th: c.th }
        Column {
            x: 16; y: 14
            width: parent.width - 32
            spacing: 6
            Text { text: Qt.formatTime(c.agora, "hh:mm:ss"); color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 30; font.weight: Font.Light; font.features: { "tnum": 1 } }
            Text { text: { const s = c.agora.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM 'de' yyyy"); return s.charAt(0).toUpperCase() + s.slice(1) } color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 13 }
            Item { width: 1; height: 4 }
            Row {
                width: parent.width; height: 32
                Text {
                    width: parent.width - 72
                    text: { const s = c.mes.toLocaleDateString(Qt.locale("pt_BR"), "MMMM 'de' yyyy"); return s.charAt(0).toUpperCase() + s.slice(1) }
                    color: Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter
                }
                Botao { glifo: "back"; implicitWidth: 32; implicitHeight: 32; tamGlifo: 15; onClicado: c.mes = new Date(c.mes.getFullYear(), c.mes.getMonth() - 1, 1) }
                Botao { glifo: "fwd"; implicitWidth: 32; implicitHeight: 32; tamGlifo: 15; onClicado: c.mes = new Date(c.mes.getFullYear(), c.mes.getMonth() + 1, 1) }
            }
            Grid {
                id: dias
                columns: 7
                readonly property real cw: parent.width / 7
                Repeater {
                    model: ["D", "S", "T", "Q", "Q", "S", "S"]
                    delegate: Text { required property string modelData; width: dias.cw; height: 28; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: modelData; color: Tema.mut; font.family: Tema.fonte; font.pixelSize: 12; font.weight: Font.DemiBold }
                }
                Repeater {
                    model: 42
                    delegate: Item {
                        required property int index
                        readonly property date dia: { const f = new Date(c.mes); f.setDate(1 - c.mes.getDay() + index); return f }
                        readonly property bool hoje: dia.toDateString() === c.agora.toDateString()
                        readonly property bool fora: dia.getMonth() !== c.mes.getMonth()
                        width: dias.cw; height: 34
                        Rectangle { anchors.centerIn: parent; width: 30; height: 30; radius: 15; color: parent.hoje ? Tema.acc : "transparent" }
                        Text { anchors.centerIn: parent; text: parent.dia.getDate(); color: parent.hoje ? Tema.onacc : Tema.ink; opacity: parent.fora ? 0.4 : 1; font.family: Tema.fonte; font.pixelSize: 13; font.weight: parent.hoje ? Font.Bold : Font.Normal }
                    }
                }
            }
        }
    }
}
