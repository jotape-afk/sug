// Tela de bloqueio do SUG, no estilo do protótipo: wallpaper desfocado e escurecido, o símbolo, o relógio
// grande, a data e a senha. Quem mostra é o bloqueador do KDE (kscreenlocker); se este arquivo der erro,
// ele usa a tela de bloqueio dele, então ninguém fica trancado pra fora.
// Teste sem bloquear de verdade: /usr/libexec/kscreenlocker_greet --testing --shell org.sug.lockscreen
import QtQuick
import QtQuick.Effects
import QtQuick.Window

Item {
    id: tela
    property bool locked: false
    property bool viewVisible: false      // o kscreenlocker procura essa propriedade
    property bool capsLockOn: false
    property string senhaPendente: ""     // Enter antes do sistema pedir a senha: guarda e manda quando pedir
    property bool pedindo: false          // já clicou/digitou: mostra o campo de senha
    property bool entrou: false
    property string aviso: ""
    readonly property string fonte: "M PLUS 1"
    readonly property color acc: "#86bfe0"
    property date agora: new Date()
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: tela.agora = new Date() }

    // ---------- fundo: o wallpaper do bloqueio, desfocado e escurecido ----------
    Rectangle { anchors.fill: parent; color: "#0b1117" }
    MultiEffect {
        anchors.fill: parent
        visible: typeof wallpaper !== "undefined" && wallpaper !== null
        source: (typeof wallpaper !== "undefined") ? wallpaper : null
        blurEnabled: true
        blur: tela.pedindo ? 1.0 : 0.6
        blurMax: 48
        brightness: tela.pedindo ? -0.38 : -0.26
        Behavior on blur { NumberAnimation { duration: 400 } }
        Behavior on brightness { NumberAnimation { duration: 400 } }
        autoPaddingEnabled: false
    }

    // ---------- topo: símbolo, relógio, data ----------
    Column {
        id: topo
        anchors.horizontalCenter: parent.horizontalCenter
        y: tela.height * 0.11 - (tela.pedindo ? 30 : 0)
        Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
        spacing: 10
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Rectangle {
                width: 30; height: 30; radius: 9; color: tela.acc
                anchors.verticalCenter: parent.verticalCenter
                // o poste do SUG, simplificado
                Rectangle { x: 14; y: 8; width: 2.6; height: 16; radius: 1.3; color: "#10161b" }
                Rectangle { x: 10; y: 7; width: 9; height: 2.6; radius: 1.3; color: "#10161b" }
                Rectangle { x: 8.5; y: 9; width: 4; height: 4; radius: 2; color: "#10161b" }
            }
            Text { text: "SUG"; color: "white"; font.family: tela.fonte; font.pixelSize: 20; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(tela.agora, "hh:mm")
            color: "white"; font.family: tela.fonte; font.weight: Font.Medium
            font.pixelSize: Math.max(64, Math.min(124, tela.height * 0.13))
            font.features: { "tnum": 1 }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: { const s = tela.agora.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) }
            color: "white"; font.family: tela.fonte; font.pixelSize: 17
        }
    }

    // ---------- meio: entrar / senha ----------
    Item {
        id: meio
        anchors.centerIn: parent
        anchors.verticalCenterOffset: tela.height * 0.08
        width: 320; height: 170

        // antes de clicar: o botão "Entrar" do protótipo
        Rectangle {
            id: entrar
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(250, te.implicitWidth + 48); height: 46
            radius: 12
            color: ea.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
            border.width: 1.5; border.color: Qt.rgba(1, 1, 1, 0.8)
            opacity: tela.pedindo ? 0 : 1
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Text { id: te; anchors.centerIn: parent; text: "Entrar"; color: "white"; font.family: tela.fonte; font.pixelSize: 15 }
            MouseArea { id: ea; anchors.fill: parent; hoverEnabled: true; onClicked: tela.pedir() }
        }

        // depois: você e a senha
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12
            opacity: tela.pedindo ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 260 } }
            Item {
                width: 72; height: 72
                anchors.horizontalCenter: parent.horizontalCenter
                Rectangle { anchors.fill: parent; radius: 36; color: tela.acc }
                Text { anchors.centerIn: parent; text: (typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName ? kscreenlocker_userName : "?").charAt(0).toUpperCase(); color: "#10161b"; font.family: tela.fonte; font.pixelSize: 30; font.weight: Font.Bold }
                Image {
                    id: foto
                    anchors.fill: parent
                    source: typeof kscreenlocker_userImage !== "undefined" ? kscreenlocker_userImage : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: false
                    layer.enabled: true
                }
                Rectangle { id: fm; anchors.fill: parent; radius: 36; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: parent; source: foto; maskEnabled: true; maskSource: fm; maskThresholdMin: 0.5; maskSpreadAtMin: 1; visible: foto.status === Image.Ready }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: typeof kscreenlocker_userName !== "undefined" ? kscreenlocker_userName : ""
                color: "white"; font.family: tela.fonte; font.pixelSize: 17; font.weight: Font.Medium
            }
            Rectangle {
                id: caixa
                width: 280; height: 44
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 12
                color: Qt.rgba(1, 1, 1, 0.12)
                border.width: senha.activeFocus ? 2 : 1.5
                border.color: senha.activeFocus ? tela.acc : Qt.rgba(1, 1, 1, 0.5)
                TextInput {
                    id: senha
                    anchors { left: parent.left; right: ir.left; leftMargin: 16; rightMargin: 6; verticalCenter: parent.verticalCenter }
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: "white"
                    font.family: tela.fonte; font.pixelSize: 16
                    selectionColor: tela.acc
                    enabled: !tela.entrou
                    clip: true
                    Keys.onReturnPressed: tela.tentar()
                    Keys.onEnterPressed: tela.tentar()
                    Keys.onEscapePressed: { text = ""; tela.pedindo = false; tela.forceActiveFocus() }
                    Text { visible: !senha.text; text: "Senha"; color: Qt.rgba(1, 1, 1, 0.6); font: senha.font; anchors.verticalCenter: parent.verticalCenter }
                }
                Rectangle {
                    id: ir
                    anchors.right: parent.right; anchors.rightMargin: 5; anchors.verticalCenter: parent.verticalCenter
                    width: 34; height: 34; radius: 9
                    color: ia.containsMouse ? tela.acc : Qt.rgba(1, 1, 1, 0.16)
                    Text { anchors.centerIn: parent; text: "→"; color: ia.containsMouse ? "#10161b" : "white"; font.pixelSize: 18 }
                    MouseArea { id: ia; anchors.fill: parent; hoverEnabled: true; onClicked: tela.tentar() }
                }
                SequentialAnimation {
                    id: treme
                    NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
                    NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: 10; duration: 70 }
                    NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: -6; duration: 60 }
                    NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tela.aviso || (tela.capsLockOn ? "Caps Lock está ligado" : "")
                color: "white"; opacity: 0.9; font.family: tela.fonte; font.pixelSize: 13
            }
        }
    }

    // qualquer tecla ou clique mostra o campo de senha
    focus: true
    Keys.onPressed: (e) => {
        if (tela.pedindo) return
        tela.pedir()
        if (e.text && e.text.length === 1 && e.text >= " ") senha.text = e.text
        e.accepted = true
    }
    MouseArea { anchors.fill: parent; z: -1; onClicked: tela.pedir() }

    // Igual à tela de bloqueio do KDE: a verificação de senha começa assim que a tela acorda e fica viva
    // (um "batimento" por segundo); no Enter, a senha vai direto pro sistema.
    function pedir() {
        pedindo = true
        senha.forceActiveFocus()
        if (Window.window) Window.window.requestActivate()
        if (typeof authenticator !== "undefined") authenticator.startAuthenticating()
    }
    Timer {
        interval: 1000
        repeat: true
        running: tela.pedindo && !tela.entrou && typeof authenticator !== "undefined" && !authenticator.unlocked
        onTriggered: authenticator.startAuthenticating()
    }
    function tentar() {
        if (typeof authenticator === "undefined" || entrou) return
        aviso = ""
        if (!pedindo) { pedir(); return }
        const s = senha.text
        // o sistema ainda não pediu a senha (ou está esperando um tempo depois de errar): guarda e manda quando pedir
        if (authenticator.pamTimeout === true || !authenticator.promptForSecret) { senhaPendente = s; authenticator.startAuthenticating(); return }
        authenticator.respond(s)
    }

    Connections {
        target: typeof authenticator !== "undefined" ? authenticator : null
        ignoreUnknownSignals: true
        function onFailed(tipo) {
            if (tipo !== undefined && tipo != 0) return          // falha do leitor de digital etc.: ignora
            tela.aviso = "Senha errada. Tente de novo."
            senha.text = ""
            treme.restart()
            authenticator.startAuthenticating()
            senha.forceActiveFocus()
        }
        function onInfoMessageChanged() { if (authenticator.infoMessage) tela.aviso = authenticator.infoMessage }
        function onErrorMessageChanged() { if (authenticator.errorMessage) tela.aviso = authenticator.errorMessage }
        function onPromptForSecretChanged() {
            senha.forceActiveFocus()
            if (tela.senhaPendente) { const s = tela.senhaPendente; tela.senhaPendente = ""; authenticator.respond(s) }
        }
        function onPamTimeoutChanged() {
            if (!authenticator.pamTimeout && tela.senhaPendente) { const s = tela.senhaPendente; tela.senhaPendente = ""; authenticator.respond(s) }
        }
        function onSucceeded() {
            tela.entrou = true
            authenticator.stopAuthenticating()
            Qt.quit()
        }
    }
}
