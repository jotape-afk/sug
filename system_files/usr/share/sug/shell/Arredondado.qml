import QtQuick
import QtQuick.Effects
MultiEffect {
    property Item fonte
    property Item mascara
    source: fonte
    maskEnabled: true
    maskSource: mascara
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1.0
}
