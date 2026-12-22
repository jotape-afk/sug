import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

Kirigami.FormLayout {
    id: raiz
    property string cfg_Image
    property string cfg_Transicao
    property real cfg_OrigemX
    property real cfg_OrigemY
    property int cfg_Duracao

    readonly property var tipos: [["circulo", "Círculo"], ["onda", "Onda"], ["deslizar", "Deslizar"], ["esmaecer", "Esmaecer"], ["nenhuma", "Sem animação"]]

    QQC.ComboBox {
        Kirigami.FormData.label: "Transição:"
        model: raiz.tipos.map(t => t[1])
        currentIndex: Math.max(0, raiz.tipos.findIndex(t => t[0] === raiz.cfg_Transicao))
        onActivated: (i) => raiz.cfg_Transicao = raiz.tipos[i][0]
    }
    QQC.SpinBox {
        Kirigami.FormData.label: "Duração (ms):"
        from: 200; to: 3000; stepSize: 50
        value: raiz.cfg_Duracao
        onValueModified: raiz.cfg_Duracao = value
    }
    P5Support.DataSource { id: exec; engine: "executable"; onNewData: (f) => disconnectSource(f) }
    QQC.Button {
        Kirigami.FormData.label: "Imagem:"
        text: "Abrir o carrossel (Win+W)"
        icon.name: "preferences-desktop-wallpaper"
        onClicked: exec.connectSource("sug-carrossel #" + Date.now())
    }
    QQC.Label { text: decodeURIComponent(raiz.cfg_Image.replace("file://", "")); opacity: 0.7; elide: Text.ElideMiddle; Layout.maximumWidth: Kirigami.Units.gridUnit * 25 }
}
