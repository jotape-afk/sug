import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.sug.ui

PlasmoidItem {
    id: raiz
    preferredRepresentation: compactRepresentation
    Plasmoid.icon: "sug-logo"
    toolTipMainText: "Menu iniciar"
    toolTipSubText: "Tecla Windows"

    property var apps: []
    property var recentes: []
    // apps da grade, na ordem do protótipo (o primeiro que existir de cada linha)
    readonly property var preferidos: [
        ["org.kde.dolphin"], ["org.mozilla.firefox", "firefox"], ["steam", "com.valvesoftware.Steam"], ["org.kde.konsole"],
        ["sug-tarefas", "io.missioncenter.MissionCenter"], ["systemsettings", "org.kde.systemsettings"], ["sug-carrossel"],
        ["org.kde.elisa", "com.spotify.Client", "spotify"], ["org.kde.gwenview"], ["org.kde.kate", "org.kde.kwrite"],
        ["libreoffice-writer", "org.libreoffice.LibreOffice.writer"], ["org.kde.discover"], ["net.lutris.Lutris", "lutris"],
        ["com.heroicgameslauncher.hgl"], ["org.kde.spectacle"], ["org.kde.ark"], ["org.kde.kcalc", "org.kde.kalk"], ["sug-windows"]]
    readonly property var fixados: {
        const tem = {}
        apps.forEach(a => tem[a.id] = true)
        return preferidos.map(l => l.find(i => tem[i])).filter(i => i)
    }

    KCoreAddons.KUser { id: usuario }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (fonte, dados) => {
            disconnectSource(fonte)
            if (fonte === "/usr/libexec/sug/menu-dados") {
                try { const d = JSON.parse(dados.stdout); raiz.apps = d.apps; raiz.recentes = d.recentes } catch (e) { console.warn("SUG menu:", e) }
            }
        }
        function rodar(cmd) { connectSource(cmd) }
    }
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    function abrir(cmd) { raiz.expanded = false; exec.rodar(cmd + " #" + Date.now()) }

    Component.onCompleted: exec.rodar("/usr/libexec/sug/menu-dados")
    onExpandedChanged: if (expanded) exec.rodar("/usr/libexec/sug/menu-dados")

    compactRepresentation: MouseArea {
        id: botao
        Layout.minimumWidth: Kirigami.Units.iconSizes.medium
        Layout.minimumHeight: Kirigami.Units.iconSizes.medium
        hoverEnabled: true
        onClicked: raiz.expanded = !raiz.expanded
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 8
            color: raiz.expanded ? Qt.rgba(1, 1, 1, 0.16) : botao.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
            Behavior on color { ColorAnimation { duration: 150 } }
        }
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) * 0.72
            height: width
            source: "sug-logo"
            scale: botao.pressed ? 0.88 : 1
            Behavior on scale { NumberAnimation { duration: 120 } }
        }
    }

    fullRepresentation: MenuSUG {
        id: menuCheio
        Layout.preferredWidth: Kirigami.Units.gridUnit * 31
        Layout.preferredHeight: Kirigami.Units.gridUnit * 34
        Layout.minimumWidth: Kirigami.Units.gridUnit * 24
        Layout.minimumHeight: Kirigami.Units.gridUnit * 24
        apps: raiz.apps
        fixados: raiz.fixados
        recentes: raiz.recentes
        usuario: usuario.loginName
        avatar: usuario.faceIconUrl
        ajustes: [
            { nome: "Trocar wallpaper", cmd: "sug-carrossel" },
            { nome: "Transição do wallpaper", cmd: "systemsettings kcm_wallpaper" },
            { nome: "Cor de destaque", cmd: "systemsettings kcm_colors" },
            { nome: "Tema claro e escuro", cmd: "systemsettings kcm_lookandfeel" },
            { nome: "Estilo dos ícones", cmd: "systemsettings kcm_icons" },
            { nome: "Atalhos do teclado", cmd: "systemsettings kcm_keys" },
            { nome: "Prioridade no mosaico", cmd: "sug mosaico" },
            { nome: "Monitores e resolução", cmd: "systemsettings kcm_kscreen" },
            { nome: "Som", cmd: "systemsettings kcm_pulseaudio" },
            { nome: "Wi-Fi e internet", cmd: "systemsettings kcm_networkmanagement" },
            { nome: "Bluetooth", cmd: "systemsettings kcm_bluetooth" },
            { nome: "Energia", cmd: "systemsettings kcm_powerdevilprofilesconfig" },
            { nome: "Mouse", cmd: "systemsettings kcm_mouse" },
            { nome: "Data e hora", cmd: "systemsettings kcm_clock" },
            { nome: "Usuários", cmd: "systemsettings kcm_users" },
            { nome: "Aplicativos padrão", cmd: "systemsettings kcm_componentchooser" },
            { nome: "Gerenciador de tarefas", cmd: "sug tarefas" },
            { nome: "Atualizar o sistema", cmd: "konsole -e sug atualizar" },
            { nome: "Mudar o símbolo do terminal", cmd: "konsole -e sug logo" }
        ]
        onAbrirApp: (a) => raiz.abrir("gio launch " + raiz.q(a.arquivo) + " || kioclient exec " + raiz.q(a.arquivo))
        onAbrirRecente: (r) => { raiz.expanded = false; Qt.openUrlExternally(r.url) }
        onAbrirAjuste: (s) => raiz.abrir(s.cmd)
        onBuscarTudo: (t) => raiz.abrir("gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.query " + raiz.q(t))
        onBotaoAjustes: raiz.abrir("systemsettings")
        onBotaoWindows: raiz.abrir("sug-windows")
        onBotaoBloquear: raiz.abrir("loginctl lock-session")
        onBotaoEnergia: raiz.abrir("gdbus call --session --dest org.kde.LogoutPrompt --object-path /LogoutPrompt --method org.kde.LogoutPrompt.promptAll || gdbus call --session --dest org.kde.ksmserver --object-path /KSMServer --method org.kde.KSMServerInterface.logout 1 0 0")
        Connections {
            target: raiz
            function onExpandedChanged() { if (raiz.expanded) menuCheio.limpar() }
        }
    }
}
