# SUG: acerta os atalhos antes do KWin subir (roda no login, uma vez por versão).
# O KWin só lê os atalhos ao iniciar, por isso isto precisa rodar aqui e não depois.
SUG_ATALHOS_V=2
SUG_MARCA="${XDG_CONFIG_HOME:-$HOME/.config}/sug/atalhos-v${SUG_ATALHOS_V}"
if [ ! -e "$SUG_MARCA" ] && command -v kwriteconfig6 > /dev/null 2>&1; then
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "Edit Tiles" "Meta+Shift+T,Meta+T,Alternar Editor de Blocos"
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "SUG Mosaico" "Meta+T,Meta+T,SUG: organizar as janelas em mosaico"
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "SUG Mosaico Principal" "Meta+Shift+Up,Meta+Shift+Up,SUG: janela atual vira principal no mosaico"
    kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "SUG Mosaico Apoio" "Meta+Shift+Down,Meta+Shift+Down,SUG: janela atual vira apoio no mosaico"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group sug-tarefas.desktop --key _launch "Ctrl+Shift+Esc"
    kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.spectacle.desktop --key RectangularRegionScreenShot "$(printf 'Meta+Shift+S\tMeta+Shift+Print')"
    mkdir -p "$(dirname "$SUG_MARCA")" && touch "$SUG_MARCA"
fi
unset SUG_ATALHOS_V SUG_MARCA
