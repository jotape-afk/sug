// Layout do SUG, igual ao protótipo:
// barra flutuante embaixo com medidores na esquerda, menu + apps + wallpapers + mosaico no meio,
// botão do Windows, bandeja e relógio na direita; relógio grande e música na área de trabalho.

var panel = new Panel;
panel.location = "bottom";
panel.height = Math.round(gridUnit * 2.7);
panel.floating = true;

panel.addWidget("org.sug.medidores");
panel.addWidget("org.kde.plasma.panelspacer");

panel.addWidget("org.sug.menu");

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
tarefas.writeConfig("iconSpacing", 2);

panel.addWidget("org.sug.botoes");
panel.addWidget("org.kde.plasma.panelspacer");

panel.addWidget("org.sug.windows");
panel.addWidget("org.kde.plasma.systemtray");
var hora = panel.addWidget("org.kde.plasma.digitalclock");
hora.currentConfigGroup = ["Appearance"];
hora.writeConfig("showDate", true);
hora.writeConfig("dateDisplayFormat", "BelowTime");
hora.writeConfig("dateFormat", "shortDate");
panel.addWidget("org.kde.plasma.showdesktop");

var todas = desktops();
for (var i = 0; i < todas.length; i++) {
    var d = todas[i];
    d.wallpaperPlugin = "org.sug.wallpaper";
    d.currentConfigGroup = ["Wallpaper", "org.sug.wallpaper", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/SUG-Montanha/contents/images/2560x1440.jpg");
    d.writeConfig("Transicao", "circulo");
}

// widgets: no canto direito de cima, como no protótipo
if (todas.length > 0) {
    var tela = screenGeometry(todas[0].screen);
    todas[0].addWidget("org.sug.relogio", tela.width - 340 - 24, 24, 340, 140);
    todas[0].addWidget("org.sug.musica", tela.width - 360 - 24, 180, 360, 196);
}
