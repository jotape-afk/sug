# Roda no login (antes do KWin). Marca se é a sessão SUG ou a do KDE e acerta a tecla Windows sozinha.
# programas do KDE usam o tema de vidro do SUG (o da interface é gerado por cima, com as cores do wallpaper)
if [ ! -e "${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum/kvantum.kvconfig" ]; then
    mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum"
    printf '[General]\ntheme=SUG\n' > "${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum/kvantum.kvconfig"
fi
if [ "${SUG_SESSAO:-}" = 1 ]; then
    touch "${XDG_RUNTIME_DIR}/sug-sessao"
    # tela de bloqueio do SUG (o bloqueador do KDE pega o "shell" daqui; se der erro, ele usa a dele)
    export PLASMA_DEFAULT_SHELL=org.sug.lockscreen
    kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "org.sug.Shell,/Shell,org.sug.Shell,menu"
else
    rm -f "${XDG_RUNTIME_DIR}/sug-sessao"
    export PLASMA_DEFAULT_SHELL=org.kde.plasma.desktop
    kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "org.kde.plasmashell,/PlasmaShell,org.kde.PlasmaShell,activateLauncherMenu"
fi
