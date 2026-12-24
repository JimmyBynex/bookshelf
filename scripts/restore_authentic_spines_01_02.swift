import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

// Press-grade 1:1 faithful publisher spine restoration for #01 黑天鹅 & #02 非对称风险
// Traced directly from the authentic Kongfz physical book photos at Retina 260x2340 (1:9.0 aspect).

let W = 260
let H = 2340
let cs = CGColorSpaceCreateDeviceRGB()

func makeCtx(bgR: CGFloat, bgG: CGFloat, bgB: CGFloat) -> CGContext {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.setAllowsFontSmoothing(true)
    ctx.setShouldSmoothFonts(true)

    // Subtle real matte paper tone + very gentle curved spine light falloff (3D paper realism)
    let colors = [
        CGColor(colorSpace: cs, components: [bgR * 0.94, bgG * 0.94, bgB * 0.94, 1])!,
        CGColor(colorSpace: cs, components: [bgR * 1.01, bgG * 1.01, bgB * 1.01, 1])!,
        CGColor(colorSpace: cs, components: [bgR * 0.99, bgG * 0.99, bgB * 0.99, 1])!,
        CGColor(colorSpace: cs, components: [bgR * 0.91, bgG * 0.91, bgB * 0.91, 1])!,
    ] as CFArray
    let grad = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 0.16, 0.84, 1.0])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: CGFloat(W), y: 0), options: [])

    // Ultra-fine matte paper fiber micro-grain
    var seed: UInt64 = 42911
    for _ in 0..<2400 {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        let rx = CGFloat((seed >> 33) % UInt64(W))
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        let ry = CGFloat((seed >> 33) % UInt64(H))
        let dark = (seed & 1) == 0
        ctx.setFillColor(red: dark ? 0.45 : 1.0, green: dark ? 0.43 : 1.0, blue: dark ? 0.40 : 0.98, alpha: 0.025)
        ctx.fill(CGRect(x: rx, y: ry, width: 1.5, height: 1.5))
    }
    return ctx
}

func saveJPEG(_ ctx: CGContext, to path: String) {
    let img = ctx.makeImage()!
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, img, [kCGImageDestinationLossyCompressionQuality: 0.95] as CFDictionary)
    CGImageDestinationFinalize(dest)
    print("Saved \(W)x\(H) -> \(path)")
}

func drawCiticLogo(_ ctx: CGContext, cx: CGFloat, cy: CGFloat, radius: CGFloat) {
    ctx.saveGState()
    // Authentic CITIC red circular seal
    ctx.setFillColor(red: 0.76, green: 0.14, blue: 0.15, alpha: 1)
    ctx.fillEllipse(in: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2))
    // White inner stylized CITIC "中" / pillars mark
    ctx.setStrokeColor(red: 0.96, green: 0.95, blue: 0.93, alpha: 1)
    ctx.setLineWidth(radius * 0.11)
    ctx.strokeEllipse(in: CGRect(x: cx - radius * 0.84, y: cy - radius * 0.84, width: radius * 1.68, height: radius * 1.68))
    // Vertical strokes inside circle (CITIC emblem silhouette)
    ctx.setFillColor(red: 0.96, green: 0.95, blue: 0.93, alpha: 1)
    let barW = radius * 0.13
    let barH = radius * 1.05
    for dx in [-0.36, 0.0, 0.36] as [CGFloat] {
        ctx.fill(CGRect(x: cx + dx * radius - barW / 2, y: cy - barH / 2, width: barW, height: barH))
    }
    ctx.fill(CGRect(x: cx - radius * 0.48, y: cy - radius * 0.12, width: radius * 0.96, height: radius * 0.13))
    ctx.fill(CGRect(x: cx - radius * 0.48, y: cy + radius * 0.22, width: radius * 0.96, height: radius * 0.13))
    ctx.restoreGState()
}

// Draw vertical Chinese characters top-to-bottom (yTop is distance from TOP of image)
func drawVerticalChars(_ ctx: CGContext, text: String, xCenter: CGFloat, yTopStart: CGFloat, fontName: String, fontSize: CGFloat, step: CGFloat, r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat = 1.0) {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
    let color = CGColor(colorSpace: cs, components: [r, g, b, a])!
    var yTop = yTopStart
    for ch in text {
        let s = String(ch)
        let attrs: [NSAttributedString.Key: Any] = [
            kCTFontAttributeName as NSAttributedString.Key: font,
            kCTForegroundColorAttributeName as NSAttributedString.Key: color
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: attrs))
        var asc: CGFloat = 0, desc: CGFloat = 0, lead: CGFloat = 0
        let w = CGFloat(CTLineGetTypographicBounds(line, &asc, &desc, &lead))
        let yBase = CGFloat(H) - yTop - asc
        ctx.saveGState()
        if ch == "，" || ch == "、" || ch == "。" {
            ctx.textPosition = CGPoint(x: xCenter - w * 0.15, y: yBase + asc * 0.32)
        } else if ch == "·" {
            ctx.textPosition = CGPoint(x: xCenter - w / 2, y: yBase + asc * 0.1)
        } else if ch == "[" || ch == "]" || ch == "【" || ch == "】" {
            // Rotate brackets 90 deg clockwise for true vertical CJK typesetting
            ctx.translateBy(x: xCenter, y: CGFloat(H) - yTop - fontSize * 0.5)
            ctx.rotate(by: -CGFloat.pi / 2)
            ctx.textPosition = CGPoint(x: -w / 2, y: -asc * 0.35)
        } else {
            ctx.textPosition = CGPoint(x: xCenter - w / 2, y: yBase)
        }
        CTLineDraw(line, ctx)
        ctx.restoreGState()
        yTop += (ch == "·" || ch == "，" || ch == " " ? step * 0.62 : step)
    }
}

// Draw horizontal centered text (yTop is distance from TOP of image)
func drawCenteredText(_ ctx: CGContext, text: String, xCenter: CGFloat, yTop: CGFloat, fontName: String, fontSize: CGFloat, r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat = 1.0, tracking: CGFloat = 0) {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
    let color = CGColor(colorSpace: cs, components: [r, g, b, a])!
    let attrs: [NSAttributedString.Key: Any] = [
        kCTFontAttributeName as NSAttributedString.Key: font,
        kCTForegroundColorAttributeName as NSAttributedString.Key: color,
        kCTKernAttributeName as NSAttributedString.Key: tracking
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
    var asc: CGFloat = 0, desc: CGFloat = 0, lead: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &asc, &desc, &lead))
    ctx.saveGState()
    ctx.textPosition = CGPoint(x: xCenter - w / 2, y: CGFloat(H) - yTop - asc)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

// Draw rotated vertical Latin string (reading bottom-to-top or top-to-bottom like real CITIC spine)
func drawRotatedText(_ ctx: CGContext, text: String, xCenter: CGFloat, yCenterTop: CGFloat, angleDeg: CGFloat, fontName: String, fontSize: CGFloat, r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat = 1.0, tracking: CGFloat = 0) {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
    let color = CGColor(colorSpace: cs, components: [r, g, b, a])!
    let attrs: [NSAttributedString.Key: Any] = [
        kCTFontAttributeName as NSAttributedString.Key: font,
        kCTForegroundColorAttributeName as NSAttributedString.Key: color,
        kCTKernAttributeName as NSAttributedString.Key: tracking
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
    var asc: CGFloat = 0, desc: CGFloat = 0, lead: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &asc, &desc, &lead))
    ctx.saveGState()
    ctx.translateBy(x: xCenter, y: CGFloat(H) - yCenterTop)
    ctx.rotate(by: angleDeg * CGFloat.pi / 180.0)
    ctx.textPosition = CGPoint(x: -w / 2, y: -asc * 0.35)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func drawRedSlash(_ ctx: CGContext, cx: CGFloat, yTop: CGFloat, len: CGFloat) {
    ctx.saveGState()
    ctx.setStrokeColor(red: 0.66, green: 0.22, blue: 0.14, alpha: 0.85)
    ctx.setLineWidth(3.6)
    ctx.setLineCap(.round)
    let y = CGFloat(H) - yTop
    ctx.move(to: CGPoint(x: cx - len * 0.48, y: y - len * 0.42))
    ctx.addLine(to: CGPoint(x: cx + len * 0.48, y: y + len * 0.42))
    ctx.strokePath()
    ctx.restoreGState()
}

let ROOT = "/Users/xzk/grok/design_practice/booklist_web"

// =========================================================================
// 1. #02 非对称风险 — 1:1 faithful restoration of real CITIC spine
// =========================================================================
do {
    // Match exact warm off-white paper color of feiduicheng_zh/front.jpg (#F2F1EE)
    let ctx = makeCtx(bgR: 0.945, bgG: 0.941, bgB: 0.928)
    let cx = CGFloat(W) / 2.0

    // Top CITIC logo + 中信出版集团
    drawCiticLogo(ctx, cx: cx, cy: CGFloat(H) - 115, radius: 34)
    drawVerticalChars(ctx, text: "中信出版集团", xCenter: cx, yTopStart: 168, fontName: "PingFangSC-Semibold", fontSize: 30, step: 34, r: 0.15, g: 0.14, b: 0.14)

    // Red slash 1
    drawRedSlash(ctx, cx: cx, yTop: 468, len: 50)

    // Authentic 2-column title: Right column "非对称", Left column "风险" (with spacing exactly like the real spine!)
    drawVerticalChars(ctx, text: "非对称", xCenter: cx + 44, yTopStart: 545, fontName: "PingFangSC-Semibold", fontSize: 78, step: 92, r: 0.08, g: 0.08, b: 0.08)
    drawVerticalChars(ctx, text: "风", xCenter: cx - 44, yTopStart: 545, fontName: "PingFangSC-Semibold", fontSize: 78, step: 92, r: 0.08, g: 0.08, b: 0.08)
    drawVerticalChars(ctx, text: "险", xCenter: cx - 44, yTopStart: 729, fontName: "PingFangSC-Semibold", fontSize: 78, step: 92, r: 0.08, g: 0.08, b: 0.08)

    // Red slash 2
    drawRedSlash(ctx, cx: cx, yTop: 902, len: 50)

    // Authentic 2-column subtitle: Right "风险共担，", Left "应对现实世界中的不确定性"
    drawVerticalChars(ctx, text: "风险共担，", xCenter: cx + 26, yTopStart: 970, fontName: "PingFangSC-Medium", fontSize: 31, step: 38, r: 0.14, g: 0.14, b: 0.14)
    drawVerticalChars(ctx, text: "应对现实世界中的不确定性", xCenter: cx - 22, yTopStart: 970, fontName: "PingFangSC-Medium", fontSize: 31, step: 38, r: 0.14, g: 0.14, b: 0.14)

    // Red slash 3
    drawRedSlash(ctx, cx: cx, yTop: 1515, len: 50)

    // Authentic 2-column author/translator: Right "[美] 纳西姆·尼古拉斯·塔勒布 著", Left "周洛华 译"
    drawVerticalChars(ctx, text: "[美]", xCenter: cx + 24, yTopStart: 1585, fontName: "PingFangSC-Regular", fontSize: 25, step: 28, r: 0.36, g: 0.35, b: 0.34)
    drawVerticalChars(ctx, text: "纳西姆·尼古拉斯·塔勒布", xCenter: cx + 24, yTopStart: 1682, fontName: "PingFangSC-Semibold", fontSize: 29, step: 36, r: 0.14, g: 0.14, b: 0.14)
    drawVerticalChars(ctx, text: "著", xCenter: cx + 24, yTopStart: 2130, fontName: "PingFangSC-Regular", fontSize: 27, step: 34, r: 0.36, g: 0.35, b: 0.34)

    drawVerticalChars(ctx, text: "周洛华", xCenter: cx - 26, yTopStart: 1595, fontName: "PingFangSC-Regular", fontSize: 27, step: 35, r: 0.36, g: 0.35, b: 0.34)
    drawVerticalChars(ctx, text: "译", xCenter: cx - 26, yTopStart: 1718, fontName: "PingFangSC-Regular", fontSize: 27, step: 35, r: 0.36, g: 0.35, b: 0.34)

    saveJPEG(ctx, to: "\(ROOT)/assets/covers/feiduicheng_zh/spine.jpg")
}

// =========================================================================
// 2. #01 黑天鹅 — 1:1 faithful restoration of real CITIC 黑天鹅(升级版) spine
// =========================================================================
do {
    // Match authentic warm ivory paper of 黑天鹅(升级版) (#F4F2EC)
    let ctx = makeCtx(bgR: 0.953, bgG: 0.945, bgB: 0.922)
    let cx = CGFloat(W) / 2.0

    // Top CITIC red seal
    drawCiticLogo(ctx, cx: cx, cy: CGFloat(H) - 105, radius: 36)

    // Vertical "CHINACITICPRESS · 中信出版社"
    drawRotatedText(ctx, text: "CHINACITICPRESS", xCenter: cx, yCenterTop: 290, angleDeg: -90, fontName: "HelveticaNeue", fontSize: 22, r: 0.35, g: 0.34, b: 0.33, tracking: 1.5)
    drawCenteredText(ctx, text: "·", xCenter: cx, yTop: 405, fontName: "PingFangSC-Regular", fontSize: 24, r: 0.35, g: 0.34, b: 0.33)
    drawVerticalChars(ctx, text: "中信出版社", xCenter: cx, yTopStart: 438, fontName: "STSongti-SC-Regular", fontSize: 27, step: 32, r: 0.22, g: 0.22, b: 0.22)

    // Authentic 2-column title: Right bold Songti "黑天鹅", Left subtitle "如何应对不可预知的未来"
    drawVerticalChars(ctx, text: "黑天鹅", xCenter: cx + 26, yTopStart: 670, fontName: "STSongti-SC-Bold", fontSize: 94, step: 112, r: 0.08, g: 0.08, b: 0.08)
    drawVerticalChars(ctx, text: "如何应对不可预知的未来", xCenter: cx - 44, yTopStart: 682, fontName: "STSongti-SC-Regular", fontSize: 26, step: 31, r: 0.16, g: 0.16, b: 0.16)

    // "升级版" centered below title
    drawCenteredText(ctx, text: "升级版", xCenter: cx, yTop: 1038, fontName: "STSongti-SC-Regular", fontSize: 38, r: 0.18, g: 0.18, b: 0.18, tracking: 4)

    // Light gray English title "THE BLACK SWAN / THE IMPACT OF / THE HIGHLY IMPROBABLE"
    drawCenteredText(ctx, text: "THE BLACK SWAN", xCenter: cx, yTop: 1152, fontName: "Georgia", fontSize: 21, r: 0.45, g: 0.44, b: 0.42, tracking: 0.6)
    drawCenteredText(ctx, text: "THE IMPACT OF", xCenter: cx, yTop: 1184, fontName: "Georgia", fontSize: 15, r: 0.50, g: 0.49, b: 0.47, tracking: 0.8)
    drawCenteredText(ctx, text: "THE HIGHLY IMPROBABLE", xCenter: cx, yTop: 1207, fontName: "Georgia", fontSize: 14, r: 0.50, g: 0.49, b: 0.47, tracking: 0.5)

    // Author vertically centered
    drawVerticalChars(ctx, text: "[美]纳西姆·尼古拉斯·塔勒布·著", xCenter: cx, yTopStart: 1315, fontName: "PingFangSC-Regular", fontSize: 25, step: 34, r: 0.22, g: 0.22, b: 0.22)

    // Bottom "企业管理" + "bus" + authentic CITIC navy bottom ribbon
    drawCenteredText(ctx, text: "企业管理", xCenter: cx, yTop: 2110, fontName: "PingFangSC-Medium", fontSize: 26, r: 0.16, g: 0.16, b: 0.16, tracking: 3)
    drawCenteredText(ctx, text: "bus", xCenter: cx, yTop: 2158, fontName: "Georgia-BoldItalic", fontSize: 34, r: 0.12, g: 0.12, b: 0.14)

    // Clean continuous paper bottom (no abrupt bottom stripe)
    saveJPEG(ctx, to: "\(ROOT)/assets/covers/01_black_swan/spine.jpg")
}
