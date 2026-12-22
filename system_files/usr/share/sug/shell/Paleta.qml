// Tira a paleta do wallpaper (mesma conta do protótipo): destaque = matiz mais forte, painel = média.
import QtQuick

Canvas {
    id: c
    width: 64; height: 36
    property string imagem: ""
    signal pronta(string imagem, var paleta)
    renderStrategy: Canvas.Immediate
    property string carregando: ""
    onImagemChanged: {
        if (!imagem) return
        const u = "file://" + encodeURI(imagem)
        carregando = u
        if (isImageLoaded(u)) requestPaint(); else loadImage(u)
    }
    onImageLoaded: requestPaint()
    onPaint: {
        const u = carregando
        if (!u || !isImageLoaded(u)) return
        const g = getContext("2d")
        g.clearRect(0, 0, 64, 36)
        g.drawImage(u, 0, 0, 64, 36)
        const d = g.getImageData(0, 0, 64, 36).data
        let n = 0, R = 0, G = 0, B = 0
        const bins = []
        for (let k = 0; k < 24; k++) bins.push({ w: 0, h: 0, s: 0 })
        for (let i = 0; i < d.length; i += 4) {
            const r = d[i] / 255, gg = d[i + 1] / 255, b = d[i + 2] / 255
            R += r; G += gg; B += b; n++
            const M = Math.max(r, gg, b), m = Math.min(r, gg, b), l = (M + m) / 2, cc = M - m
            if (cc < 0.08) continue
            const s = cc / (1 - Math.abs(2 * l - 1))
            const h = (M === r ? ((gg - b) / cc + 6) % 6 : M === gg ? (b - r) / cc + 2 : (r - gg) / cc + 4) * 60
            const w = s * (1 - Math.abs(2 * l - 1)), q = bins[Math.floor(h / 15) % 24]
            q.w += w; q.h += h * w; q.s += s * w
        }
        const media = Qt.rgba(R / n, G / n, B / n, 1)
        const ah = Math.max(0, media.hslHue) * 360, as = media.hslSaturation * 100
        const best = bins.reduce((a, x) => x.w > a.w ? x : a)
        const cl = (v, a, b) => Math.max(a, Math.min(b, v))
        c.pronta(imagem.replace(/^file:\/\//, ""), {
            h: Math.round(best.w ? best.h / best.w : ah),
            s: Math.round(cl((best.w ? best.s / best.w * 100 : as) + 10, 30, 88)),
            l: 68,
            t: Math.round(ah),
            ts: Math.round(Math.min(as, 45))
        })
    }
}
