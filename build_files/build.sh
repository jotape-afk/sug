#!/bin/bash
# Monta o SUG em cima do Bazzite. Roda dentro do build da imagem (GitHub Actions).
set -ouex pipefail

### 1. Arquivos do SUG (tema, wallpapers, sons, scripts)
cp -avf "/ctx/system_files"/. /
chmod 755 /usr/bin/sug /usr/bin/sug-fetch /usr/bin/sug-windows /usr/bin/sug-carrossel /usr/bin/sug-shell-cmd /usr/libexec/sug/*

### 2. Pacotes que o SUG usa (a maioria já vem no Bazzite)
dnf5 install -y --skip-unavailable fastfetch efibootmgr kdialog kf6-kconfig

### 2b. O "qml" (roda o carrossel de wallpapers). No Fedora ele vem no pacote -devel,
# então instala, guarda só o programa e tira o resto pra imagem não engordar.
QML_BIN=""
for c in /usr/lib64/qt6/bin/qml /usr/bin/qml-qt6 /usr/bin/qml6; do [ -x "$c" ] && QML_BIN="$c" && break; done
if [ -z "$QML_BIN" ]; then
    dnf5 install -y qt6-qtdeclarative-devel
    cp /usr/lib64/qt6/bin/qml /usr/libexec/sug/qml
    dnf5 remove -y qt6-qtdeclarative-devel
else
    cp "$QML_BIN" /usr/libexec/sug/qml
fi
chmod 755 /usr/libexec/sug/qml
! ldd /usr/libexec/sug/qml | grep "not found"   # confere se não falta nenhuma biblioteca
test -f /usr/lib64/qt6/qml/org/sug/ui/qmldir

### 2c. Interface própria do SUG (0.5): Quickshell desenha barra, menu, carrossel e widgets;
# as janelas continuam com o KWin. python3-gobject é pra ponte com o sistema.
# Quickshell 0.3+ (desfoque de verdade) vem do COPR oficial indicado pelo projeto; se não der, fica o do Fedora.
if dnf5 -y copr enable errornointernet/quickshell && dnf5 install -y --allowerasing quickshell; then
    echo "Quickshell do COPR"
else
    dnf5 install -y quickshell
fi
dnf5 -y copr disable errornointernet/quickshell || true
dnf5 install -y python3-gobject kvantum wl-clipboard
command -v quickshell || command -v qs
rpm -q quickshell
# versão sem a linha do desfoque de verdade, pra Quickshell antigo
sed '/BackgroundEffect/d' /usr/share/sug/shell/shell.qml > /usr/share/sug/shell/shell-sem-desfoque.qml
fc-cache -f /usr/share/fonts/sug

# os ícones da área de trabalho usam o FolderListModel do Qt; sem ele a interface não abre
if ! ls -d /usr/lib64/qt6/qml/Qt/labs/folderlistmodel >/dev/null 2>&1; then
    dnf5 -y install qt6-qtdeclarative || true
    ls -d /usr/lib64/qt6/qml/Qt/labs/folderlistmodel || { echo "SUG: falta Qt.labs.folderlistmodel"; exit 1; }
fi
echo "SUG: Qt.labs.folderlistmodel ok"

# Tela de login: o tema SUG só vale se a imagem usa o SDDM (o Plasma Login Manager não aceita temas)
if [ -x /usr/bin/sddm-greeter-qt6 ] || [ -x /usr/bin/sddm-greeter ]; then
    echo "SUG: SDDM encontrado, usando o tema de login do SUG"
    if [ -f /etc/sddm.conf ] && grep -q '^Current=' /etc/sddm.conf; then sed -i 's/^Current=.*/Current=sug/' /etc/sddm.conf; fi
    grep -rh '^Current=' /etc/sddm.conf /etc/sddm.conf.d/ /usr/lib/sddm/sddm.conf.d/ 2>/dev/null || true
else
    echo "SUG: sem SDDM (gerenciador de login: $(ls /usr/lib/systemd/system/ | grep -E 'sddm|plasmalogin|gdm' | tr '\n' ' ')), tema de login não se aplica"
    rm -f /etc/sddm.conf.d/zz-sug.conf
fi
systemctl --global enable sug-shell.service

### 2d. Janelas de vidro (0.6): borda de janela própria (Aurorae) e tema Kvantum pros programas do KDE.
# Aqui sai a versão padrão; a interface gera de novo com as cores do wallpaper de cada um.
python3 /usr/libexec/sug/visual '{}' --pasta /usr/share/aurorae/themes/SUG --so-borda
python3 /usr/libexec/sug/visual '{}' --kvantum-em /usr/share/Kvantum/SUG
test -f /usr/share/aurorae/themes/SUG/decoration.svg
ls /usr/share/Kvantum/SUG/

### 3. Nome do sistema
sed -i 's/^NAME=.*/NAME="SUG"/; s/^PRETTY_NAME=.*/PRETTY_NAME="SUG (so us guri)"/' /usr/lib/os-release

### 4. Configuração padrão do KDE pra todo usuário novo
k() { kwriteconfig6 --file "/etc/xdg/$1" "${@:2}"; }

# visual: tema do SUG, cores escuras, destaque tirado do wallpaper, clique duplo como no Windows
k kdeglobals --group KDE --key LookAndFeelPackage org.sug.desktop
k kdeglobals --group KDE --key SingleClick false
k kdeglobals --group General --key ColorScheme SUG
k kdeglobals --group General --key accentColorFromWallpaper true
k kdeglobals --group Sounds --key Theme sug
k kdeglobals --group Sounds --key Enable true
k ksplashrc --group KSplash --key Engine KSplashQML
k ksplashrc --group KSplash --key Theme org.sug.desktop

# janelas: desfoque, Alt+Tab com miniaturas, botões minimizar/maximizar/fechar, mosaico do SUG ligado
k kwinrc --group Plugins --key blurEnabled true
k kwinrc --group Plugins --key contrastEnabled true
k kwinrc --group Plugins --key sug-mosaicoEnabled true
k kwinrc --group Plugins --key sug-janelasEnabled true
k kwinrc --group Plugins --key sug-layoutsEnabled true
k kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
k kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__SUG
k kwinrc --group org.kde.kdecoration2 --key BorderSize Normal
k kdeglobals --group KDE --key widgetStyle kvantum
# a fonte do protótipo em tudo do sistema
k kdeglobals --group General --key font "M PLUS 1,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
k kdeglobals --group General --key menuFont "M PLUS 1,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
k kdeglobals --group General --key toolBarFont "M PLUS 1,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
k kdeglobals --group General --key smallestReadableFont "M PLUS 1,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
k kdeglobals --group General --key fixed "M PLUS 1 Code,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
k kdeglobals --group WM --key activeFont "M PLUS 1,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"
k kwinrc --group Effect-blur --key BlurStrength 12
k kwinrc --group TabBox --key LayoutName thumbnail_grid
k kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
k kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight IAX

# atalhos no estilo Windows
k kglobalshortcutsrc --group services --group sug-tarefas.desktop --key _launch "Ctrl+Shift+Esc"
k kglobalshortcutsrc --group services --group org.kde.spectacle.desktop --key RectangularRegionScreenShot "$(printf 'Meta+Shift+S\tMeta+Shift+Print')"
# o editor de blocos do KDE sai do Meta+T pra dar lugar ao mosaico do SUG
k kglobalshortcutsrc --group kwin --key "Edit Tiles" "Meta+Shift+T,Meta+T,Toggle Tiles Editor"

### 5. Serviços
systemctl enable sug-flatpaks.service

### 6. Ícones novos
gtk-update-icon-cache -f /usr/share/icons/hicolor || true
