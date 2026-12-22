// Painel de vidro do SUG: fundo escuro translúcido com borda clara fina (o fundo dos cartões do protótipo).
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    property real opacidade: 0.66
    radius: 14
    color: Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b, opacidade)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.13)
}
