// Os ícones de traço do protótipo (busca, energia, play...).
import QtQuick
Image {
    property string nome: ""
    property bool escuro: false
    source: nome ? Tema.glifo(nome + (escuro ? "-escuro" : "")) : ""
    sourceSize: Qt.size(width * 2, height * 2)
    width: 18; height: 18
    smooth: true
}
