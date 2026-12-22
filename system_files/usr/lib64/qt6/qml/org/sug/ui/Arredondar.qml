// Recorta o conteúdo com cantos arredondados (capa da música, avatar).
import QtQuick
import QtQuick.Effects

Item {
    id: raiz
    property real raio: 12
    default property alias conteudo: dentro.data
    Item { id: dentro; anchors.fill: parent; layer.enabled: true; visible: false }
    Rectangle { id: mascara; anchors.fill: parent; radius: raiz.raio; layer.enabled: true; visible: false }
    MultiEffect { anchors.fill: parent; source: dentro; maskEnabled: true; maskSource: mascara; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0 }
}
