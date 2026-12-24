// Tela de login do SUG (SDDM), no estilo do protótipo: wallpaper desfocado, o símbolo, o relógio,
// você e a senha. Embaixo: a sessão (SUG ou Plasma) e os botões de energia.
import QtQuick
import QtQuick.Effects

Item {
    id: tela
    width: 1920; height: 1080
    readonly property string fonte: "M PLUS 1"
    readonly property color acc: (typeof config !== "undefined" && config.acento) ? config.acento : "#86bfe0"
    property int usuario: userModel && userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessao: sessionModel && sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string aviso: ""
    property bool tentando: false
    property date agora: new Date()
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: tela.agora = new Date() }

    // nomes dos usuários e das sessões (os modelos do SDDM, lidos por um Repeater invisível)
    property var usuarios: []
    property var sessoes: []
    Repeater { model: userModel; delegate: Item { required property string name; required property string realName; required property string icon; Component.onCompleted: tela.usuarios = tela.usuarios.concat([{ nome: name, real: realName, foto: icon }]) } }
    Repeater { model: sessionModel; delegate: Item { required property string name; Component.onCompleted: tela.sessoes = tela.sessoes.concat([name]) } }
    readonly property var eu: usuarios[usuario] || { nome: (userModel && userModel.lastUser) || "", real: "", foto: "" }

    // ---------- fundo ----------
    Rectangle { anchors.fill: parent; color: "#0b1117" }
    Image {
        id: fundo
        anchors.fill: parent
        source: (typeof config !== "undefined" && config.background) ? "file://" + config.background : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(tela.width / 2, tela.height / 2)
        visible: false
        layer.enabled: true
    }
    MultiEffect { anchors.fill: parent; source: fundo; blurEnabled: true; blur: 1; blurMax: 40; brightness: -0.34; autoPaddingEnabled: false }

    // ---------- topo ----------
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: tela.height * 0.09
        spacing: 10
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Rectangle {
                width: 30; height: 30; radius: 9; color: tela.acc
                anchors.verticalCenter: parent.verticalCenter
                Rectangle { x: 14; y: 8; width: 2.6; height: 16; radius: 1.3; color: "#10161b" }
                Rectangle { x: 10; y: 7; width: 9; height: 2.6; radius: 1.3; color: "#10161b" }
                Rectangle { x: 8.5; y: 9; width: 4; height: 4; radius: 2; color: "#10161b" }
            }
            Text { text: "SUG"; color: "white"; font.family: tela.fonte; font.pixelSize: 20; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(tela.agora, "hh:mm"); color: "white"; font.family: tela.fonte; font.weight: Font.Medium; font.pixelSize: Math.max(64, Math.min(112, tela.height * 0.11)); font.features: { "tnum": 1 } }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: { const s = tela.agora.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) } color: "white"; font.family: tela.fonte; font.pixelSize: 17 }
    }

    // ---------- meio: você e a senha ----------
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: tela.height * 0.1
        spacing: 12
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18
            Botao { visible: tela.usuarios.length > 1; texto: "‹"; onClicado: { tela.usuario = (tela.usuario - 1 + tela.usuarios.length) % tela.usuarios.length; senha.text = ""; senha.forceActiveFocus() } anchors.verticalCenter: parent.verticalCenter }
            Item {
                width: 84; height: 84
                Rectangle { anchors.fill: parent; radius: 42; color: tela.acc }
                Text { anchors.centerIn: parent; text: (tela.eu.real || tela.eu.nome || "?").charAt(0).toUpperCase(); color: "#10161b"; font.family: tela.fonte; font.pixelSize: 34; font.weight: Font.Bold }
                Image { id: foto; anchors.fill: parent; source: tela.eu.foto ? "file://" + tela.eu.foto : ""; fillMode: Image.PreserveAspectCrop; visible: false; layer.enabled: true }
                Rectangle { id: fm; anchors.fill: parent; radius: 42; visible: false; layer.enabled: true }
                MultiEffect { anchors.fill: parent; source: foto; maskEnabled: true; maskSource: fm; maskThresholdMin: 0.5; maskSpreadAtMin: 1; visible: foto.status === Image.Ready }
            }
            Botao { visible: tela.usuarios.length > 1; texto: "›"; onClicado: { tela.usuario = (tela.usuario + 1) % tela.usuarios.length; senha.text = ""; senha.forceActiveFocus() } anchors.verticalCenter: parent.verticalCenter }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: tela.eu.real || tela.eu.nome; color: "white"; font.family: tela.fonte; font.pixelSize: 18; font.weight: Font.Medium }
        Rectangle {
            id: caixa
            width: 290; height: 46
            anchors.horizontalCenter: parent.horizontalCenter
            radius: 12
            color: Qt.rgba(1, 1, 1, 0.12)
            border.width: senha.activeFocus ? 2 : 1.5
            border.color: senha.activeFocus ? tela.acc : Qt.rgba(1, 1, 1, 0.5)
            TextInput {
                id: senha
                focus: true
                anchors { left: parent.left; right: ir.left; leftMargin: 16; rightMargin: 6; verticalCenter: parent.verticalCenter }
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: "white"
                font.family: tela.fonte; font.pixelSize: 16
                selectionColor: tela.acc
                enabled: !tela.tentando
                clip: true
                Keys.onReturnPressed: tela.entrar()
                Keys.onEnterPressed: tela.entrar()
                Text { visible: !senha.text; text: "Senha"; color: Qt.rgba(1, 1, 1, 0.6); font: senha.font; anchors.verticalCenter: parent.verticalCenter }
            }
            Rectangle {
                id: ir
                anchors.right: parent.right; anchors.rightMargin: 5; anchors.verticalCenter: parent.verticalCenter
                width: 36; height: 36; radius: 9
                color: ia.containsMouse ? tela.acc : Qt.rgba(1, 1, 1, 0.16)
                Text { anchors.centerIn: parent; text: "→"; color: ia.containsMouse ? "#10161b" : "white"; font.pixelSize: 18 }
                MouseArea { id: ia; anchors.fill: parent; hoverEnabled: true; onClicked: tela.entrar() }
            }
            SequentialAnimation {
                id: treme
                NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
                NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: 10; duration: 70 }
                NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: -6; duration: 60 }
                NumberAnimation { target: caixa; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
            }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: tela.aviso || (keyboard && keyboard.capsLock ? "Caps Lock está ligado" : ""); color: "white"; opacity: 0.9; font.family: tela.fonte; font.pixelSize: 13 }
    }

    // ---------- rodapé: sessão e energia ----------
    Row {
        anchors { left: parent.left; bottom: parent.bottom; margins: 24 }
        spacing: 8
        Text { text: "Sessão:"; color: "white"; opacity: 0.75; font.family: tela.fonte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
        Repeater {
            model: tela.sessoes
            delegate: Botao {
                required property string modelData
                required property int index
                texto: modelData
                destaque: index === tela.sessao
                onClicado: { tela.sessao = index; senha.forceActiveFocus() }
            }
        }
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
        spacing: 8
        Botao { visible: sddm.canSuspend; texto: "Suspender"; onClicado: sddm.suspend() }
        Botao { visible: sddm.canReboot; texto: "Reiniciar"; onClicado: sddm.reboot() }
        Botao { visible: sddm.canPowerOff; texto: "Desligar"; onClicado: sddm.powerOff() }
    }

    function entrar() {
        if (tentando) return
        aviso = ""
        tentando = true
        sddm.login(eu.nome, senha.text, sessao)
    }
    Connections {
        target: sddm
        function onLoginFailed() { tela.tentando = false; tela.aviso = "Senha errada. Tente de novo."; senha.selectAll(); senha.forceActiveFocus(); treme.restart() }
        function onLoginSucceeded() { tela.aviso = "" }
    }
    Component.onCompleted: senha.forceActiveFocus()

    component Botao: Rectangle {
        id: b
        property string texto
        property bool destaque: false
        signal clicado()
        width: tb.implicitWidth + 26; height: 36
        radius: 10
        color: destaque ? tela.acc : ba.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.08)
        border.width: 1; border.color: Qt.rgba(1, 1, 1, destaque ? 0 : 0.25)
        Text { id: tb; anchors.centerIn: parent; text: b.texto; color: b.destaque ? "#10161b" : "white"; font.family: tela.fonte; font.pixelSize: 14; font.weight: b.destaque ? Font.DemiBold : Font.Normal }
        MouseArea { id: ba; anchors.fill: parent; hoverEnabled: true; onClicked: b.clicado() }
    }
}
