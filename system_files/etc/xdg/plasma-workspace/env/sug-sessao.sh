# Roda no login (antes do KWin). Marca se é a sessão SUG ou a do KDE e acerta a tecla Windows sozinha.
# programas do KDE usam o tema de vidro do SUG (o da interface é gerado por cima, com as cores do wallpaper)
if [ ! -e "${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum/kvantum.kvconfig" ]; then
    mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum"
    printf '[General]\ntheme=SUG\n' > "${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum/kvantum.kvconfig"
fi
if [ "${SUG_SESSAO:-}" = 1 ]; then
    touch "${XDG_RUNTIME_DIR}/sug-sessao"
    # tela de bloqueio do SUG (o bloqueador do KDE pega o "shell" daqui; se der erro, ele usa a dele)
    # ("sug bloqueio kde" volta pra tela de bloqueio do KDE)
    [ -e "${XDG_CONFIG_HOME:-$HOME/.config}/sug/bloqueio-kde" ] || export PLASMA_DEFAULT_SHELL=org.sug.lockscreen
    kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "org.sug.Shell,/Shell,org.sug.Shell,menu"
    # Pastas no explorador do SUG e fotos no visualizador do SUG (uma vez só; depois vale o que a pessoa escolher).
    # Fica no mimeapps.list da pessoa, que ganha de qualquer padrão do sistema ou do KDE.
    m="${XDG_CONFIG_HOME:-$HOME/.config}/sug/apps-padrao-1"
    if [ ! -e "$m" ]; then
        xdg-mime default sug-arquivos.desktop inode/directory 2>/dev/null
        for t in image/png image/jpeg image/webp image/gif image/bmp image/avif; do xdg-mime default sug-imagens.desktop "$t" 2>/dev/null; done
        xdg-mime default sug-notas.desktop text/plain 2>/dev/null
        mkdir -p "$(dirname "$m")" && touch "$m"
    fi
    # Alt+Tab do SUG (grade com miniaturas, nas cores do tema)
    kwriteconfig6 --file kwinrc --group TabBox --key LayoutName sug
else
    rm -f "${XDG_RUNTIME_DIR}/sug-sessao"
    export PLASMA_DEFAULT_SHELL=org.kde.plasma.desktop
    kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta "org.kde.plasmashell,/PlasmaShell,org.kde.PlasmaShell,activateLauncherMenu"
    [ "$(kreadconfig6 --file kwinrc --group TabBox --key LayoutName)" = sug ] && kwriteconfig6 --file kwinrc --group TabBox --key LayoutName thumbnail_grid
fi
