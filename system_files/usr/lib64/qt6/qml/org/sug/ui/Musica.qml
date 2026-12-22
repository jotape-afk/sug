// Widget de música: capa, nome, artista, controles e as barras (igual ao protótipo).
import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: m
    property bool temPlayer: false
    property bool tocando: false
    property string titulo: ""
    property string artista: ""
    property url capa: ""
    signal anterior()
    signal alternar()
    signal proxima()
    implicitWidth: 360
    implicitHeight: 190

    Row {
        id: topo
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        spacing: 14
        Arredondar {
            width: 72; height: 72; raio: 12
            Rectangle { anchors.fill: parent; color: Qt.rgba(1, 1, 1, 0.1) }
            Kirigami.Icon { anchors.centerIn: parent; width: 36; height: 36; source: "media-optical-audio"; visible: capaImg.status !== Image.Ready }
            Image { id: capaImg; anchors.fill: parent; source: m.capa; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(144, 144) }
        }
        Column {
            width: topo.width - 72 - topo.spacing
            spacing: 2
            Text { width: parent.width; text: m.temPlayer ? (m.titulo || "Sem título") : "Nada tocando"; color: Kirigami.Theme.textColor; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Text { width: parent.width; text: m.temPlayer ? m.artista : "Abra uma música no Spotify, no navegador ou no Elisa"; color: Kirigami.Theme.disabledTextColor; font.pixelSize: 13; elide: Text.ElideRight; wrapMode: m.temPlayer ? Text.NoWrap : Text.WordWrap; maximumLineCount: 2 }
            Row {
                visible: m.temPlayer
                spacing: 4
                topPadding: 4
                leftPadding: -8
                Botao { icone: "media-skip-backward"; width: 36; height: 36; radius: 18; onClicado: m.anterior() }
                Botao { icone: m.tocando ? "media-playback-pause" : "media-playback-start"; destaque: true; width: 36; height: 36; radius: 18; onClicado: m.alternar() }
                Botao { icone: "media-skip-forward"; width: 36; height: 36; radius: 18; onClicado: m.proxima() }
            }
        }
    }
    Barras {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; top: topo.bottom; margins: 16; topMargin: 10 }
        tocando: m.tocando
    }
}
