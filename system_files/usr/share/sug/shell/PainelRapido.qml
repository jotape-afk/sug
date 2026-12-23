// Ajustes rápidos do protótipo: Wi-Fi, Avisos, Luz noturna e Tema claro; volume (e brilho, em notebook).
import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: q
    property real gx: 0
    property real gy: 0
    property real tw: 1920
    property real th: 1080
    implicitHeight: col.implicitHeight + 28
    readonly property var saida: Pipewire.defaultAudioSink
    PwObjectTracker { objects: q.saida ? [q.saida] : [] }

    Vidro { anchors.fill: parent; raio: Tema.raio * 1.1; gx: q.gx; gy: q.gy; tw: q.tw; th: q.th }
    Column {
        id: col
        x: 14; y: 14
        width: parent.width - 28
        spacing: 12
        Grid {
            id: tog
            width: parent.width
            columns: 2
            spacing: 8
            readonly property real cw: (width - 8) / 2
            Repeater {
                model: [
                    ["wifi", "Wi-Fi", Estado.wifiLigado, () => Estado.ligarWifi(!Estado.wifiLigado)],
                    ["bell", "Avisos", !Estado.cfg.naoPerturbe, () => Estado.ajustar({ naoPerturbe: !Estado.cfg.naoPerturbe })],
                    ["moon", "Luz noturna", !!Estado.cfg.luzNoturna, () => Estado.ligarLuzNoturna(!Estado.cfg.luzNoturna)],
                    ["sun", "Tema claro", Estado.cfg.tema === "claro", () => Estado.ajustar({ tema: Estado.cfg.tema === "claro" ? "escuro" : "claro" })]
                ]
                delegate: Rectangle {
                    required property var modelData
                    width: tog.cw; height: 52
                    radius: Tema.raio * 0.7
                    readonly property bool on: modelData[2]
                    color: on ? Tema.acc : ta.containsMouse ? Tema.sel : Tema.hov
                    Behavior on color { ColorAnimation { duration: 160 } }
                    Row {
                        x: 14; anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Glifo { nome: modelData[0]; cor: parent.parent.on ? Tema.onacc : Tema.ink; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: modelData[1]; color: parent.parent.on ? Tema.onacc : Tema.ink; font.family: Tema.fonte; font.pixelSize: 14; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
                    }
                    scale: ta.pressed ? 0.96 : 1
                    Behavior on scale { NumberAnimation { duration: 110 } }
                    MouseArea { id: ta; anchors.fill: parent; hoverEnabled: true; onClicked: modelData[3]() }
                }
            }
        }
        LinhaDeslizante {
            glifo: q.saida && q.saida.audio && q.saida.audio.muted ? "mute" : "vol"
            valor: q.saida && q.saida.audio ? q.saida.audio.volume : 0
            onMudou: (v) => { if (q.saida && q.saida.audio) { q.saida.audio.volume = v; if (v > 0) q.saida.audio.muted = false } }
            onClicouIcone: if (q.saida && q.saida.audio) q.saida.audio.muted = !q.saida.audio.muted
        }
        LinhaDeslizante {
            visible: Estado.temBrilho
            glifo: "sun"
            valor: Estado.brilho
            onMudou: (v) => Estado.mudarBrilho(v)
        }
        Row {
            spacing: 8
            Botao { texto: "Redes Wi-Fi"; glifo: "wifi"; implicitHeight: 34; border.width: 1; border.color: Tema.linha; onClicado: { Estado.painel = ""; Estado.rodar(["systemsettings", "kcm_networkmanagement"]) } }
            Botao { texto: "Todos os ajustes"; destaque: true; implicitHeight: 34; onClicado: { Estado.painel = ""; Estado.ajustesAba = "look"; Estado.ajustesAberto = true } }
        }
    }

    component LinhaDeslizante: Row {
        id: ld
        property string glifo
        property real valor: 0
        signal mudou(real v)
        signal clicouIcone()
        width: col.width
        spacing: 10
        Botao { glifo: ld.glifo; implicitWidth: 34; implicitHeight: 34; anchors.verticalCenter: parent.verticalCenter; onClicado: ld.clicouIcone() }
        Item {
            id: trilho
            width: ld.width - 34 - 52 - 20; height: 30
            anchors.verticalCenter: parent.verticalCenter
            property real v: ld.valor
            Rectangle {
                y: parent.height / 2 - 3; width: parent.width; height: 6; radius: 3; color: Tema.hov
                Rectangle { width: Math.max(0, Math.min(1, trilho.v)) * parent.width; height: parent.height; radius: 3; color: Tema.acc }
            }
            Rectangle {
                x: Math.max(0, Math.min(1, trilho.v)) * (trilho.width - width); y: parent.height / 2 - 9
                width: 18; height: 18; radius: 9; color: "white"; border.width: 1; border.color: Qt.rgba(0, 0, 0, 0.25)
            }
            MouseArea {
                id: mt
                anchors.fill: parent
                function por(x) { trilho.v = Math.max(0, Math.min(1, x / width)); ld.mudou(trilho.v) }
                onPressed: (m) => por(m.x)
                onPositionChanged: (m) => { if (pressed) por(m.x) }
                onWheel: (w) => { trilho.v = Math.max(0, Math.min(1, trilho.v + (w.angleDelta.y > 0 ? 0.05 : -0.05))); ld.mudou(trilho.v) }
            }
            Connections { target: ld; function onValorChanged() { if (!mt.pressed) trilho.v = ld.valor } }
        }
        Text { width: 52; horizontalAlignment: Text.AlignRight; text: Math.round(trilho.v * 100) + "%"; color: Tema.mut; font.family: Tema.mono; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
    }
}
