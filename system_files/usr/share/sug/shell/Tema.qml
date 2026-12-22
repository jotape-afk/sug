pragma Singleton
// Cores e medidas do SUG, iguais às do protótipo. A cor de destaque e a do painel vêm do wallpaper.
import QtQuick
import Quickshell

Singleton {
    id: t
    property color acc: "#86bfe0"
    property color onacc: "#0c1a24"
    property color pnl: "#10181f"
    readonly property color ink: "#f3f7fa"
    readonly property color mut: Qt.rgba(0.953, 0.969, 0.98, 0.7)
    readonly property color hov: Qt.rgba(1, 1, 1, 0.1)
    readonly property color sel: Qt.rgba(1, 1, 1, 0.17)
    readonly property color linha: Qt.rgba(1, 1, 1, 0.13)
    property real pa: 0.66          // opacidade do vidro
    property real raio: 14
    property int barh: 52
    property real velocidade: 1     // 1 = normal; maior = mais devagar
    readonly property string fonte: "M PLUS 1"
    readonly property string mono: "M PLUS 1 Code"
    // cubic-bezier(.22,1,.36,1) do protótipo
    readonly property var curva: [0.22, 1, 0.36, 1, 1, 1]

    Behavior on acc { ColorAnimation { duration: 1000; easing.type: Easing.BezierSpline; easing.bezierCurve: t.curva } }
    Behavior on pnl { ColorAnimation { duration: 1000; easing.type: Easing.BezierSpline; easing.bezierCurve: t.curva } }
    Behavior on onacc { ColorAnimation { duration: 1000 } }

    function hsl(h, s, l) { return Qt.hsla(((h % 360) + 360) % 360 / 360, Math.max(0, Math.min(100, s)) / 100, Math.max(0, Math.min(100, l)) / 100, 1) }
    function lum(c) {
        const f = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b)
    }
    // p = {h, s, l, t, ts}: a paleta tirada do wallpaper (mesma conta do protótipo)
    function aplicar(p) {
        if (!p) return
        const a = hsl(p.h, p.s, p.l)
        acc = a
        onacc = lum(a) > 0.3 ? "#10161b" : "#ffffff"
        pnl = hsl(p.t, p.ts, 11)
    }
    function hex(c) {
        const h = v => Math.round(v * 255).toString(16).padStart(2, "0")
        return "#" + h(c.r) + h(c.g) + h(c.b)
    }
    function glifo(nome) { return Qt.resolvedUrl("glifos/" + nome + ".svg") }
    function vidro(a) { return Qt.rgba(pnl.r, pnl.g, pnl.b, a === undefined ? pa : a) }
}
