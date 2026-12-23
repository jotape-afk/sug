// Os ícones de traço do protótipo (busca, energia, play...), na cor do texto.
import QtQuick
Image {
    property string nome: ""
    property color cor: Tema.ink
    source: nome ? Tema.glifo(nome, cor) : ""
    sourceSize: Qt.size(width * 2, height * 2)
    width: 18; height: 18
    smooth: true
}
