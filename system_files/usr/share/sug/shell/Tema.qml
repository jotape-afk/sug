pragma Singleton
// Cores e medidas do SUG, iguais às do protótipo. Vêm do wallpaper e dos Ajustes (estilo, tema, opacidade...).
import QtQuick
import Quickshell
import "icones.js" as Ic

Singleton {
    id: t
    readonly property var c: Estado.cfg

    // ---- estilo ----
    readonly property string estilo: c.estilo            // vidro | anos2000 | solido
    readonly property bool y2k: estilo === "anos2000"
    readonly property bool solido: estilo === "solido"
    readonly property bool claro: c.tema === "claro"

    // ---- cores (destaque e painel animam quando mudam) ----
    property var paleta: ({ h: 200, s: 60, l: 68, t: 205, ts: 30 })
    property color acc: "#86bfe0"
    property color onacc: "#0c1a24"
    property color pnl: "#10181f"
    readonly property color ink: claro ? "#14202a" : "#f3f7fa"
    readonly property color mut: claro ? Qt.rgba(0.078, 0.125, 0.165, 0.74) : Qt.rgba(0.953, 0.969, 0.98, 0.7)
    readonly property color hov: claro ? Qt.rgba(0.04, 0.094, 0.14, 0.07) : Qt.rgba(1, 1, 1, 0.1)
    readonly property color sel: claro ? Qt.rgba(0.04, 0.094, 0.14, 0.13) : Qt.rgba(1, 1, 1, 0.17)
    readonly property color linha: claro ? Qt.rgba(0.04, 0.094, 0.14, 0.13) : Qt.rgba(1, 1, 1, 0.13)
    // texto da barra: no estilo Anos 2000 a barra é da cor do tema
    readonly property color inkBarra: y2k ? onacc : ink
    readonly property color mutBarra: y2k ? onacc : mut

    // ---- medidas ----
    readonly property real pa: solido ? 0.96 : c.pa
    readonly property real desfoque: solido ? 0 : c.desfoque
    readonly property real raio: c.raio
    readonly property int barh: c.altura
    readonly property real velocidade: c.velocidade
    readonly property string pacote: c.icones
    readonly property string fonte: "M PLUS 1"
    readonly property string mono: "M PLUS 1 Code"
    readonly property var curva: [0.22, 1, 0.36, 1, 1, 1]

    Behavior on acc { ColorAnimation { duration: 1000 * t.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: t.curva } }
    Behavior on pnl { ColorAnimation { duration: 1000 * t.velocidade; easing.type: Easing.BezierSpline; easing.bezierCurve: t.curva } }
    Behavior on onacc { ColorAnimation { duration: 600 } }

    function hsl(h, s, l) { return Qt.hsla(((h % 360) + 360) % 360 / 360, Math.max(0, Math.min(100, s)) / 100, Math.max(0, Math.min(100, l)) / 100, 1) }
    function lum(x) {
        const f = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * f(x.r) + 0.7152 * f(x.g) + 0.0722 * f(x.b)
    }
    function hex(x) {
        const h = v => ("0" + Math.round(v * 255).toString(16)).slice(-2)
        return "#" + h(x.r) + h(x.g) + h(x.b)
    }
    // mesma conta do protótipo: destaque do wallpaper (ou o escolhido), painel escuro ou claro
    function recalcular() {
        const p = paleta
        let h = p.h, s = p.s, l = p.l
        if (c.acc) { const q = Qt.color(c.acc); h = Math.max(0, q.hslHue) * 360; s = q.hslSaturation * 100; l = q.hslLightness * 100 }
        if (claro) l = Math.min(l, c.acc ? 48 : 42)
        const a = hsl(h, s, l)
        acc = a
        onacc = lum(a) > 0.3 ? "#10161b" : "#ffffff"
        pnl = claro ? hsl(p.t, Math.min(p.ts, 40), 95) : hsl(p.t, p.ts, 11)
    }
    function aplicar(p) { if (p) { paleta = p; recalcular() } }
    onClaroChanged: recalcular()
    Connections { target: Estado; function onCfgChanged() { t.recalcular() } }

    function vidro(a) { return Qt.rgba(pnl.r, pnl.g, pnl.b, a === undefined ? pa : a) }
    function glifo(nome, cor) { return Ic.glifo(nome, hex(cor === undefined ? ink : cor)) }
    // ícone de um app do protótipo no pacote escolhido (ou a imagem que a pessoa pôs)
    function iconeSug(k, pacote) {
        const meu = c.meusIcones ? c.meusIcones[k] : ""
        if (meu && pacote === undefined) return "file://" + encodeURI(meu)
        if (k === "start" && c.simbolo && pacote === undefined) return "file://" + encodeURI(c.simbolo)
        return Ic.icone(k, pacote || t.pacote, hex(acc), hex(onacc), claro)
    }
    readonly property var pacotes: Ic.PACOTES

    readonly property var coresProntas: Ic.ACC
}
