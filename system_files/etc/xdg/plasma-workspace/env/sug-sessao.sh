# Roda no login (antes do KWin). Marca se é a sessão SUG ou a do KDE e acerta a tecla Windows sozinha.
if [ "${SUG_SESSAO:-}" = 1 ]; then
    touch "${XDG_RUNTIME_DIR}/sug-sessao"
    kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "org.sug.Shell,/Shell,org.sug.Shell,menu"
else
    rm -f "${XDG_RUNTIME_DIR}/sug-sessao"
    kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "org.kde.plasmashell,/PlasmaShell,org.kde.PlasmaShell,activateLauncherMenu"
fi
