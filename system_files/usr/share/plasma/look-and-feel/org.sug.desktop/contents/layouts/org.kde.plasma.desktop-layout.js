// Layout inicial do SUG, igual ao protótipo: barra flutuante embaixo com os ícones no meio,
// bandeja, botão do Windows e relógio na direita, relógio grande e música na área de trabalho.

var panel = new Panel;
panel.location = "bottom";
panel.height = Math.round(gridUnit * 2.6);
panel.floating = true;

panel.addWidget("org.kde.plasma.panelspacer");

var menu = panel.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "sug-logo");

var tarefas = panel.addWidget("org.kde.plasma.icontasks");
tarefas.currentConfigGroup = ["General"];
tarefas.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:org.mozilla.firefox.desktop",
    "applications:steam.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:sug-tarefas.desktop",
    "applications:systemsettings.desktop"
]);

panel.addWidget("org.kde.plasma.panelspacer");

var windows = panel.addWidget("org.kde.plasma.icon");
windows.currentConfigGroup = ["General"];
windows.writeConfig("url", "file:///usr/share/applications/sug-windows.desktop");

panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");

var todas = desktops();
for (var i = 0; i < todas.length; i++) {
    var d = todas[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/SUG-Montanha/");
}

if (todas.length > 0) {
    var tela = screenGeometry(todas[0].screen);
    var x = tela.width - 440;
    todas[0].addWidget("org.kde.plasma.digitalclock", x, 40, 400, 170);
    todas[0].addWidget("org.kde.plasma.mediacontroller", x, 230, 400, 190);
}
