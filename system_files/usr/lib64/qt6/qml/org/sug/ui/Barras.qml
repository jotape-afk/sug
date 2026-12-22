// Barras que dançam enquanto toca música (o visualizador do protótipo).
import QtQuick
import org.kde.kirigami as Kirigami

Canvas {
    id: c
    property bool tocando: false
    property int quantidade: 32
    property var niveis: []
    property real t: 0
    Timer { interval: 33; repeat: true; running: c.visible && (c.tocando || c.niveis.some(v => v > 0.02)); onTriggered: { c.t += 0.033; c.requestPaint() } }
    onTocandoChanged: requestPaint()
    onPaint: {
        const g = getContext("2d"), W = width, H = height, n = quantidade, bw = W / n
        g.reset()
        const gr = g.createLinearGradient(0, H, 0, 0)
        gr.addColorStop(0, Kirigami.Theme.highlightColor)
        gr.addColorStop(1, Kirigami.Theme.textColor)
        g.fillStyle = gr
        g.globalAlpha = 0.9
        const nv = niveis.length === n ? niveis : new Array(n).fill(0)
        for (let i = 0; i < n; i++) {
            const u = i / n
            const e = Math.pow(Math.abs(Math.sin(t * 2.6 + i * 0.55) * Math.sin(t * 1.7 - i * 0.31) * Math.cos(t * 4.3 + i * 1.9)), 0.55) * (1 - 0.55 * Math.abs(u - 0.4) * 1.6)
            const alvo = tocando ? e : 0.02
            nv[i] += (alvo - nv[i]) * 0.35
            const h = Math.max(2, nv[i] * H * 0.96), x = i * bw + bw * 0.16, w = bw * 0.68, r = Math.min(w / 2, 4)
            g.beginPath()
            g.moveTo(x, H); g.lineTo(x, H - h + r); g.arcTo(x, H - h, x + r, H - h, r); g.lineTo(x + w - r, H - h); g.arcTo(x + w, H - h, x + w, H - h + r, r); g.lineTo(x + w, H)
            g.closePath(); g.fill()
        }
        niveis = nv
    }
}
