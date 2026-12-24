// Desenho dos ícones da área de trabalho, igual ao protótipo: pasta e "Este computador" na cor do tema,
// arquivo com a etiqueta da extensão, foto em miniatura. Desenhado em Shape pra acompanhar a troca de cor suave.
import QtQuick
import QtQuick.Shapes

Item {
    id: ic
    property string tipo: "arquivo"      // pasta | arquivo | imagem | pc | lixeira
    property string ext: ""
    property url imagem
    width: 52; height: 48

    // pasta
    Item {
        visible: ic.tipo === "pasta"
        width: 48; height: 44; anchors.centerIn: parent; scale: 1.04
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath { strokeWidth: -1; fillColor: Qt.rgba(Tema.acc.r * 0.62, Tema.acc.g * 0.62, Tema.acc.b * 0.62, 1); PathSvg { path: "M3 8a4 4 0 0 1 4-4h11l5 5h18a4 4 0 0 1 4 4v22H3z" } }
            ShapePath { strokeWidth: -1; fillColor: Tema.acc; PathSvg { path: "M3 15a3 3 0 0 1 3-3h36a3 3 0 0 1 3 3v21a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4z" } }
            ShapePath { strokeWidth: 1; strokeColor: Qt.rgba(1, 1, 1, 0.55); fillColor: "transparent"; PathSvg { path: "M4 15.5a2.5 2.5 0 0 1 2.5-2.5h35a2.5 2.5 0 0 1 2.5 2.5" } }
        }
    }
    // arquivo com etiqueta
    Item {
        visible: ic.tipo === "arquivo" || (ic.tipo === "imagem" && foto.status !== Image.Ready)
        width: 48; height: 44; anchors.centerIn: parent; scale: 1.04
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath { strokeWidth: -1; fillColor: "#f4f7f9"; PathSvg { path: "M11 5a3 3 0 0 1 3-3h14l9 9v28a3 3 0 0 1-3 3H14a3 3 0 0 1-3-3z" } }
            ShapePath { strokeWidth: -1; fillColor: Qt.rgba(Tema.acc.r * 0.4 + 0.769 * 0.6, Tema.acc.g * 0.4 + 0.808 * 0.6, Tema.acc.b * 0.4 + 0.839 * 0.6, 1); PathSvg { path: "M28 2v6a3 3 0 0 0 3 3h6z" } }
        }
        Rectangle {
            x: 7; y: 22; width: 26; height: 13; radius: 2.5; color: Tema.acc
            Text {
                anchors.centerIn: parent
                text: (ic.ext || "•").toUpperCase().slice(0, 4)
                color: Tema.onacc
                font.family: Tema.fonte; font.pixelSize: text.length > 3 ? 7.5 : 9.5; font.weight: Font.Bold
            }
        }
    }
    // foto: miniatura
    Image {
        id: foto
        visible: ic.tipo === "imagem" && status === Image.Ready
        anchors.centerIn: parent
        source: ic.tipo === "imagem" ? ic.imagem : ""
        asynchronous: true
        sourceSize: Qt.size(120, 92)
        width: Math.min(60, implicitWidth * Math.min(60 / Math.max(1, implicitWidth), 46 / Math.max(1, implicitHeight)))
        height: Math.min(46, implicitHeight * Math.min(60 / Math.max(1, implicitWidth), 46 / Math.max(1, implicitHeight)))
        fillMode: Image.PreserveAspectFit
    }
    // este computador
    Item {
        visible: ic.tipo === "pc"
        width: 48; height: 44; anchors.centerIn: parent; scale: 1.04
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath { strokeWidth: -1; fillColor: "#dfe6eb"; PathSvg { path: "M7 4h34a4 4 0 0 1 4 4v20a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V8a4 4 0 0 1 4-4z" } }
            ShapePath { strokeWidth: -1; fillColor: Tema.acc; PathSvg { path: "M8 7h32a2 2 0 0 1 2 2v18a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2z" } }
            ShapePath { strokeWidth: -1; fillColor: Qt.rgba(0, 0, 0, 0.28); PathSvg { path: "M6 24 18 15l8 6 6-4 10 8v2a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2z" } }
            ShapePath { strokeWidth: -1; fillColor: "#a9b6c0"; PathSvg { path: "M19 32h10l2 7H17z" } }
            ShapePath { strokeWidth: -1; fillColor: "#dfe6eb"; PathSvg { path: "M14.5 38h19a1.5 1.5 0 0 1 0 3h-19a1.5 1.5 0 0 1 0-3z" } }
        }
    }
    // lixeira: o ícone de app do pacote escolhido
    Image {
        visible: ic.tipo === "lixeira"
        anchors.centerIn: parent
        width: 48; height: 48
        source: ic.tipo === "lixeira" ? Tema.iconeSug("trash") : ""
        sourceSize: Qt.size(96, 96)
    }
}
