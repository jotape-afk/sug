import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.sug.ui

WallpaperItem {
    id: raiz

    Fundo {
        id: fundo
        anchors.fill: parent
        transicao: raiz.configuration.Transicao || "circulo"
        origemX: raiz.configuration.OrigemX
        origemY: raiz.configuration.OrigemY
        duracao: raiz.configuration.Duracao || 950
        fonte: raiz.configuration.Image || "file:///usr/share/wallpapers/SUG-Montanha/contents/images/2560x1440.jpg"
    }

    // cor de destaque do sistema tirada do wallpaper (igual ao protótipo)
    Kirigami.ImageColors {
        id: cores
        source: fundo.fonte
        onPaletteChanged: raiz.passaCor()
    }
    function passaCor() {
        if (!("accentColor" in raiz)) return
        const c = cores.dominant
        if (c && c.a > 0) raiz.accentColor = Qt.hsla(c.hslHue, Math.max(0.35, Math.min(0.8, c.hslSaturation + 0.1)), 0.62, 1)
    }
    Connections { target: fundo; function onFonteChanged() { cores.update() } }
    Component.onCompleted: cores.update()

    P5Support.DataSource { id: exec; engine: "executable"; onNewData: (f) => disconnectSource(f) }
    contextualActions: [
        PlasmaCore.Action { text: "Trocar wallpaper (Win+W)"; icon.name: "preferences-desktop-wallpaper"; onTriggered: exec.connectSource("sug-carrossel #" + Date.now()) },
        PlasmaCore.Action { text: "Próximo wallpaper"; icon.name: "go-next"; onTriggered: exec.connectSource("sug-carrossel proximo #" + Date.now()) }
    ]
}
