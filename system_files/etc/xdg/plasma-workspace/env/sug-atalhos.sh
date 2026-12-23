# SUG: acerta os atalhos antes do KWin subir (roda no login, uma vez por versão).
# O KWin só lê os atalhos ao iniciar, por isso isto precisa rodar aqui e não depois.
SUG_ATALHOS_V=5
SUG_MARCA="${XDG_CONFIG_HOME:-$HOME/.config}/sug/atalhos-v${SUG_ATALHOS_V}"
if [ ! -e "$SUG_MARCA" ] && command -v kwriteconfig6 > /dev/null 2>&1; then
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Edit Tiles" "Meta+Shift+T,Meta+T,Alternar Editor de Blocos"
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "SUG Mosaico" "Meta+T,Meta+T,SUG: organizar as janelas em mosaico"
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "SUG Mosaico Principal" "Meta+Shift+Up,Meta+Shift+Up,SUG: janela atual vira principal no mosaico"
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "SUG Mosaico Apoio" "Meta+Shift+Down,Meta+Shift+Down,SUG: janela atual vira apoio no mosaico"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group sug-tarefas.desktop --key _launch "Ctrl+Shift+Esc"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.spectacle.desktop --key RectangularRegionScreenShot "$(printf 'Meta+Shift+S\tMeta+Shift+Print')"
    # Win+W fica com o carrossel de wallpapers (a visão geral do KDE continua no Win+G, em grade)
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Overview" "none,Meta+W,Alternar visão geral"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group sug-carrossel.desktop --key _launch "Meta+W"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group sug-carrossel-proximo.desktop --key _launch "Meta+Shift+W"
    # Win+I abre os Ajustes do SUG (as Configurações do KDE continuam no menu)
    kwriteconfig6 --file kglobalshortcutsrc --group services --group systemsettings.desktop --key _launch "none"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.systemsettings.desktop --key _launch "none"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group sug-ajustes.desktop --key _launch "Meta+I"
    # Win+V abre a área de transferência do SUG (a do KDE vinha junto com a interface do KDE)
    kwriteconfig6 --file kglobalshortcutsrc --group plasmashell --key "show-on-mouse-pos" "none,Meta+V,Mostrar os itens da área de transferência na posição do mouse"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group sug-area.desktop --key _launch "Meta+V"
    mkdir -p "$(dirname "$SUG_MARCA")" && touch "$SUG_MARCA"
fi
unset SUG_ATALHOS_V SUG_MARCA
