import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

// Press-grade 260x2340 (exact 1:9.0) publisher-authentic spine generator
// Modeled directly on real Kongfz spine photos + each book's real cover palette & publisher imprint.
// Preserves the 10 already-real/bespoke books (#01, #02, #04, #05, #06, #08, #10, #18, #19, #40).

let W = 260
let H = 2340
let cs = CGColorSpaceCreateDeviceRGB()
let ROOT = "/Users/xzk/grok/design_practice/booklist_web"

struct RGB {
    let r: CGFloat, g: CGFloat, b: CGFloat
    init(_ hex: String) {
        let s = hex.replacingOccurrences(of: "#", with: "")
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.r = CGFloat((v >> 16) & 0xFF) / 255.0
        self.g = CGFloat((v >> 8) & 0xFF) / 255.0
        self.b = CGFloat(v & 0xFF) / 255.0
    }
    var cg: CGColor { CGColor(colorSpace: cs, components: [r, g, b, 1])! }
    func alpha(_ a: CGFloat) -> CGColor { CGColor(colorSpace: cs, components: [r, g, b, a])! }
}

enum SpineStyle {
    case citicClassic     // CITIC red seal + serif/sans + optional footer ribbon
    case citicBold        // CITIC bold color-block / modern business
    case ryefield         // Taiwan literary bold black Songti + English top
    case shanghaiSanlian  // Matte dark/cloth + gold serif + subtle top mark
    case newStar          // Top color cap + crisp minimalist vertical
    case firstPush        // Hunan Tech First Push mosaic band + bold Songti
    case idealist         // Guangxi Normal "i" mark + literary serif
    case nanjingPress     // Academic pastel/editorial bar + refined Songti
    case taiwanBiz        // CommonWealth bold header block + vertical TC
    case techModern       // Bold accent stripe + contemporary sans
    case commercialPress  // Two-tone cloth classic (cream top + deep cloth bottom)
    case englishWestern   // Rotated Western book spine (top-to-bottom Latin)
}

struct SpineSpec {
    let id: Int
    let slug: String
    let style: SpineStyle
    let bgHex: String
    let inkHex: String
    let accentHex: String
    let title: String
    let subtitle: String
    let author: String
    let publisher: String
    let isSerif: Bool
    let enTag: String
    let topBandH: CGFloat
    let botBandH: CGFloat
}

func makePaperCtx(_ bg: RGB, seedInit: UInt64) -> CGContext {
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.setAllowsFontSmoothing(true)
    ctx.setShouldSmoothFonts(true)

    let colors = [
        CGColor(colorSpace: cs, components: [bg.r * 0.90, bg.g * 0.90, bg.b * 0.90, 1])!,
        CGColor(colorSpace: cs, components: [min(1, bg.r * 1.03), min(1, bg.g * 1.03), min(1, bg.b * 1.03), 1])!,
        CGColor(colorSpace: cs, components: [bg.r * 0.98, bg.g * 0.98, bg.b * 0.98, 1])!,
        CGColor(colorSpace: cs, components: [bg.r * 0.87, bg.g * 0.87, bg.b * 0.87, 1])!,
    ] as CFArray
    let grad = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 0.16, 0.84, 1.0])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: CGFloat(W), y: 0), options: [])

    var seed = seedInit &+ 982451653
    for _ in 0..<2200 {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        let rx = CGFloat((seed >> 33) % UInt64(W))
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        let ry = CGFloat((seed >> 33) % UInt64(H))
        let dark = (seed & 1) == 0
        ctx.setFillColor(red: dark ? 0.25 : 1.0, green: dark ? 0.24 : 1.0, blue: dark ? 0.22 : 0.98, alpha: 0.024)
        ctx.fill(CGRect(x: rx, y: ry, width: 1.6, height: 1.6))
    }
    return ctx
}

func saveJPEG(_ ctx: CGContext, to path: String) {
    let img = ctx.makeImage()!
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, img, [kCGImageDestinationLossyCompressionQuality: 0.94] as CFDictionary)
    CGImageDestinationFinalize(dest)
}

func drawCiticSeal(_ ctx: CGContext, cx: CGFloat, yTop: CGFloat, radius: CGFloat, inverted: Bool = false) {
    let cy = CGFloat(H) - yTop
    ctx.saveGState()
    if inverted {
        ctx.setFillColor(red: 0.97, green: 0.96, blue: 0.94, alpha: 0.95)
    } else {
        ctx.setFillColor(red: 0.76, green: 0.14, blue: 0.15, alpha: 1)
    }
    ctx.fillEllipse(in: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2))
    let fg: [CGFloat] = inverted ? [0.76, 0.14, 0.15, 1] : [0.97, 0.96, 0.94, 1]
    ctx.setStrokeColor(CGColor(colorSpace: cs, components: fg)!)
    ctx.setLineWidth(radius * 0.11)
    ctx.strokeEllipse(in: CGRect(x: cx - radius * 0.84, y: cy - radius * 0.84, width: radius * 1.68, height: radius * 1.68))
    ctx.setFillColor(CGColor(colorSpace: cs, components: fg)!)
    let barW = radius * 0.13, barH = radius * 1.04
    for dx in [-0.36, 0.0, 0.36] as [CGFloat] {
        ctx.fill(CGRect(x: cx + dx * radius - barW / 2, y: cy - barH / 2, width: barW, height: barH))
    }
    ctx.fill(CGRect(x: cx - radius * 0.48, y: cy - radius * 0.12, width: radius * 0.96, height: radius * 0.13))
    ctx.fill(CGRect(x: cx - radius * 0.48, y: cy + radius * 0.22, width: radius * 0.96, height: radius * 0.13))
    ctx.restoreGState()
}

func drawVertical(_ ctx: CGContext, text: String, xCenter: CGFloat, yTopStart: CGFloat, fontName: String, fontSize: CGFloat, step: CGFloat, color: CGColor) -> CGFloat {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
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
        if ch == "，" || ch == "、" || ch == "。" || ch == "：" {
            ctx.textPosition = CGPoint(x: xCenter - w * 0.15, y: yBase + asc * 0.30)
        } else if ch == "·" || ch == "—" {
            ctx.textPosition = CGPoint(x: xCenter - w / 2, y: yBase + asc * 0.08)
        } else if ch == "[" || ch == "]" || ch == "(" || ch == ")" {
            ctx.translateBy(x: xCenter, y: CGFloat(H) - yTop - fontSize * 0.5)
            ctx.rotate(by: -CGFloat.pi / 2)
            ctx.textPosition = CGPoint(x: -w / 2, y: -asc * 0.35)
        } else {
            ctx.textPosition = CGPoint(x: xCenter - w / 2, y: yBase)
        }
        CTLineDraw(line, ctx)
        ctx.restoreGState()
        yTop += (ch == "·" || ch == "，" || ch == " " || ch == "：" ? step * 0.62 : step)
    }
    return yTop
}

func drawCentered(_ ctx: CGContext, text: String, xCenter: CGFloat, yTop: CGFloat, fontName: String, fontSize: CGFloat, color: CGColor, tracking: CGFloat = 0) {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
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

func drawRotated(_ ctx: CGContext, text: String, xCenter: CGFloat, yCenterTop: CGFloat, angleDeg: CGFloat, fontName: String, fontSize: CGFloat, color: CGColor, tracking: CGFloat = 0) {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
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
    ctx.textPosition = CGPoint(x: -w / 2, y: -asc * 0.34)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func drawRule(_ ctx: CGContext, yTop: CGFloat, width: CGFloat, color: CGColor, thickness: CGFloat = 3.0) {
    let y = CGFloat(H) - yTop
    ctx.setFillColor(color)
    ctx.fill(CGRect(x: (CGFloat(W) - width) / 2, y: y - thickness / 2, width: width, height: thickness))
}

func drawTopBand(_ ctx: CGContext, height: CGFloat, color: CGColor) {
    ctx.setFillColor(color)
    ctx.fill(CGRect(x: 0, y: CGFloat(H) - height, width: CGFloat(W), height: height))
}

func drawBotBand(_ ctx: CGContext, height: CGFloat, color: CGColor) {
    ctx.setFillColor(color)
    ctx.fill(CGRect(x: 0, y: 0, width: CGFloat(W), height: height))
}

func titleFontSize(for title: String) -> (CGFloat, CGFloat) {
    let n = title.count
    if n <= 2 { return (108, 134) }
    if n <= 3 { return (98, 118) }
    if n <= 4 { return (86, 102) }
    if n <= 6 { return (74, 88) }
    if n <= 8 { return (62, 74) }
    return (52, 62)
}

func renderSpine(_ s: SpineSpec) {
    let bg = RGB(s.bgHex)
    let ink = RGB(s.inkHex)
    let acc = RGB(s.accentHex)
    let ctx = makePaperCtx(bg, seedInit: UInt64(s.id * 7919))
    let cx = CGFloat(W) / 2.0

    let titleFont = s.isSerif ? "STSongti-SC-Bold" : "PingFangSC-Semibold"
    let subFont = s.isSerif ? "STSongti-SC-Regular" : "PingFangSC-Regular"
    let (tSize, tStep) = titleFontSize(for: s.title)

    switch s.style {
    case .englishWestern:
        if s.topBandH > 0 { drawTopBand(ctx, height: s.topBandH, color: acc.cg) }
        if s.botBandH > 0 { drawBotBand(ctx, height: s.botBandH, color: acc.cg) }
        // Author at top (horizontal or rotated)
        drawRotated(ctx, text: s.author.uppercased(), xCenter: cx, yCenterTop: 340, angleDeg: -90, fontName: "HelveticaNeue-Medium", fontSize: 28, color: ink.alpha(0.78), tracking: 2.5)
        drawRule(ctx, yTop: 615, width: 88, color: acc.cg, thickness: 4)
        // Main English title reading top-to-bottom
        let enFont = s.isSerif ? "Georgia-Bold" : "HelveticaNeue-Bold"
        let enSize: CGFloat = s.title.count > 22 ? 44 : (s.title.count > 16 ? 54 : 66)
        drawRotated(ctx, text: s.title, xCenter: cx + (s.subtitle.isEmpty ? 0 : 18), yCenterTop: 1210, angleDeg: -90, fontName: enFont, fontSize: enSize, color: ink.cg, tracking: 1.5)
        if !s.subtitle.isEmpty {
            drawRotated(ctx, text: s.subtitle, xCenter: cx - 42, yCenterTop: 1210, angleDeg: -90, fontName: "Georgia-Italic", fontSize: 24, color: ink.alpha(0.68), tracking: 0.6)
        }
        // Publisher mark at bottom
        drawRule(ctx, yTop: 1995, width: 70, color: ink.alpha(0.32), thickness: 2.5)
        let pubLines = s.publisher.split(separator: "\n").map(String.init)
        for (i, pl) in pubLines.enumerated() {
            drawCentered(ctx, text: pl, xCenter: cx, yTop: 2050 + CGFloat(i) * 34, fontName: "Georgia", fontSize: 22, color: ink.alpha(0.84), tracking: 2.2)
        }

    case .citicClassic:
        let darkBg = (bg.r * 0.299 + bg.g * 0.587 + bg.b * 0.114) < 0.45
        if s.topBandH > 0 { drawTopBand(ctx, height: s.topBandH, color: acc.cg) }
        drawCiticSeal(ctx, cx: cx, yTop: 108, radius: 34, inverted: darkBg && s.topBandH == 0)
        drawVertical(ctx, text: "中信出版集团", xCenter: cx, yTopStart: 162, fontName: subFont, fontSize: 24, step: 29, color: ink.alpha(0.75))
        drawRule(ctx, yTop: 375, width: 64, color: acc.cg, thickness: 3.5)

        // Title (+ optional side subtitle column!)
        if !s.subtitle.isEmpty {
            let _ = drawVertical(ctx, text: s.title, xCenter: cx + 26, yTopStart: 465, fontName: titleFont, fontSize: tSize, step: tStep, color: ink.cg)
            let _ = drawVertical(ctx, text: s.subtitle, xCenter: cx - 48, yTopStart: 480, fontName: subFont, fontSize: 25, step: 30, color: ink.alpha(0.66))
        } else {
            let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 475, fontName: titleFont, fontSize: tSize, step: tStep, color: ink.cg)
        }
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1360, angleDeg: -90, fontName: "Georgia", fontSize: 19, color: ink.alpha(0.45), tracking: 1.4)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1580, fontName: "PingFangSC-Regular", fontSize: 26, step: 33, color: ink.alpha(0.78))
        if s.botBandH > 0 {
            drawBotBand(ctx, height: s.botBandH, color: acc.cg)
            drawCentered(ctx, text: "CITIC", xCenter: cx, yTop: CGFloat(H) - s.botBandH + 34, fontName: "HelveticaNeue-Medium", fontSize: 20, color: RGB("#F8F6F0").alpha(0.9), tracking: 3)
        }

    case .citicBold:
        if s.topBandH > 0 { drawTopBand(ctx, height: s.topBandH, color: acc.cg) }
        drawCiticSeal(ctx, cx: cx, yTop: 112, radius: 34, inverted: (bg.r * 0.299 + bg.g * 0.587 + bg.b * 0.114) < 0.45)
        drawRule(ctx, yTop: 205, width: 56, color: acc.cg, thickness: 4)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 360, fontName: "PingFangSC-Semibold", fontSize: tSize, step: tStep, color: ink.cg)
        if !s.enTag.isEmpty {
            drawCentered(ctx, text: s.enTag, xCenter: cx, yTop: 1240, fontName: "HelveticaNeue-Bold", fontSize: 20, color: acc.cg, tracking: 1.5)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1380, fontName: "PingFangSC-Regular", fontSize: 26, step: 34, color: ink.alpha(0.78))
        drawRule(ctx, yTop: 1930, width: 48, color: acc.alpha(0.65), thickness: 2.5)
        let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 1970, fontName: "PingFangSC-Medium", fontSize: 22, step: 27, color: ink.alpha(0.78))

    case .ryefield:
        // Taiwan 麥田出版: stark English at top, monumental bold Songti Chinese, refined author & imprint at bottom
        drawCentered(ctx, text: s.enTag, xCenter: cx, yTop: 88, fontName: "Georgia", fontSize: 18, color: ink.alpha(0.78), tracking: 1.2)
        drawRule(ctx, yTop: 140, width: 120, color: ink.cg, thickness: 4)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx + 18, yTopStart: 250, fontName: "STSongti-SC-Black", fontSize: 114, step: 138, color: ink.cg)
        if !s.subtitle.isEmpty {
            let _ = drawVertical(ctx, text: s.subtitle, xCenter: cx - 54, yTopStart: 265, fontName: "STSongti-SC-Regular", fontSize: 25, step: 31, color: ink.alpha(0.76))
        }
        drawRule(ctx, yTop: 1140, width: 64, color: acc.cg, thickness: 4)
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1220, fontName: "STSongti-SC-Regular", fontSize: 28, step: 35, color: ink.alpha(0.84))
        // Bottom 麥田出版 seal
        ctx.setFillColor(ink.cg)
        ctx.fill(CGRect(x: cx - 24, y: 265, width: 48, height: 48))
        drawCentered(ctx, text: "麥", xCenter: cx, yTop: CGFloat(H) - 306, fontName: "STSongti-SC-Bold", fontSize: 30, color: bg.cg)
        let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 2095, fontName: "STSongti-SC-Regular", fontSize: 25, step: 30, color: ink.alpha(0.85))

    case .shanghaiSanlian:
        // Matte hardcover with gold foil lettering (like real Kongfz #11 人的行为!)
        drawRule(ctx, yTop: 150, width: 80, color: acc.alpha(0.75), thickness: 3)
        drawRule(ctx, yTop: 162, width: 52, color: acc.alpha(0.5), thickness: 1.5)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 270, fontName: "STSongti-SC-Bold", fontSize: tSize, step: tStep, color: acc.cg)
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1120, angleDeg: -90, fontName: "Georgia", fontSize: 21, color: ink.alpha(0.58), tracking: 2.0)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1380, fontName: "STSongti-SC-Regular", fontSize: 27, step: 34, color: ink.alpha(0.85))
        drawRule(ctx, yTop: 1995, width: 64, color: acc.alpha(0.65), thickness: 2)
        let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 2030, fontName: "STSongti-SC-Regular", fontSize: 24, step: 29, color: ink.alpha(0.78))

    case .newStar:
        // Crisp continuous spine (optional authentic top band ONLY when topBandH > 0!)
        if s.topBandH > 0 {
            drawTopBand(ctx, height: s.topBandH, color: acc.cg)
            drawCentered(ctx, text: "NEW STAR", xCenter: cx, yTop: 110, fontName: "HelveticaNeue-Medium", fontSize: 20, color: RGB("#F8F6F0").alpha(0.9), tracking: 2.4)
        } else {
            drawCentered(ctx, text: "NEW STAR", xCenter: cx, yTop: 110, fontName: "HelveticaNeue-Medium", fontSize: 19, color: acc.cg, tracking: 2.4)
            drawRule(ctx, yTop: 165, width: 64, color: acc.cg, thickness: 3.5)
        }
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 370, fontName: titleFont, fontSize: tSize, step: tStep, color: ink.cg)
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1290, angleDeg: -90, fontName: "Georgia-Italic", fontSize: 20, color: ink.alpha(0.52), tracking: 0.8)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1520, fontName: subFont, fontSize: 26, step: 33, color: ink.alpha(0.76))
        let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 2020, fontName: subFont, fontSize: 24, step: 29, color: ink.alpha(0.82))

    case .firstPush:
        // Hunan Science & Tech "第一推动" series (#13 复杂 / #14 混沌)
        if s.topBandH > 0 {
            drawTopBand(ctx, height: s.topBandH, color: acc.cg)
            // Subtle cellular automata mosaic ticks matching real 《复杂》 cover!
            var seed: UInt64 = UInt64(s.id * 12347)
            for gy in stride(from: CGFloat(H) - s.topBandH + 10, to: CGFloat(H) - 10, by: 16) {
                for gx in stride(from: CGFloat(10), to: CGFloat(W) - 10, by: 16) {
                    seed = seed &* 6364136223846793005 &+ 1
                    if (seed >> 40) % 3 == 0 {
                        ctx.setFillColor(red: 1, green: 1, blue: 1, alpha: 0.14)
                        ctx.fill(CGRect(x: gx, y: gy, width: 13, height: 13))
                    }
                }
            }
        }
        drawCentered(ctx, text: "第一推动丛书", xCenter: cx, yTop: s.topBandH + 44, fontName: "PingFangSC-Medium", fontSize: 24, color: acc.cg, tracking: 2)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: s.topBandH + 170, fontName: "STSongti-SC-Bold", fontSize: tSize, step: tStep, color: ink.cg)
        if !s.subtitle.isEmpty {
            let _ = drawVertical(ctx, text: s.subtitle, xCenter: cx, yTopStart: s.topBandH + 540, fontName: "STSongti-SC-Regular", fontSize: 28, step: 35, color: ink.alpha(0.76))
        }
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1260, angleDeg: -90, fontName: "HelveticaNeue", fontSize: 20, color: ink.alpha(0.5), tracking: 1.2)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1500, fontName: "PingFangSC-Regular", fontSize: 26, step: 33, color: ink.alpha(0.8))
        drawRule(ctx, yTop: 1940, width: 100, color: acc.alpha(0.65), thickness: 3)
        let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 1975, fontName: "STSongti-SC-Regular", fontSize: 22, step: 26, color: ink.alpha(0.78))

    case .idealist:
        // Guangxi Normal "理想国" iconic minimal `i` mark at top + refined serif (#15 狂热分子, #43 六论自发性)
        drawCentered(ctx, text: "i", xCenter: cx, yTop: 84, fontName: "Georgia-Italic", fontSize: 54, color: acc.cg)
        drawCentered(ctx, text: "理想国", xCenter: cx, yTop: 158, fontName: "STSongti-SC-Regular", fontSize: 22, color: ink.alpha(0.55), tracking: 4)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 360, fontName: "STSongti-SC-Bold", fontSize: tSize, step: tStep, color: ink.cg)
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1180, angleDeg: -90, fontName: "Georgia-Italic", fontSize: 20, color: ink.alpha(0.48), tracking: 1.0)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1460, fontName: "STSongti-SC-Regular", fontSize: 27, step: 34, color: ink.alpha(0.78))
        let _ = drawVertical(ctx, text: "广西师范大学出版社", xCenter: cx, yTopStart: 1970, fontName: "STSongti-SC-Regular", fontSize: 21, step: 25, color: ink.alpha(0.72))
        // Iconic small dark triangle emblem of Guangxi Normal Press
        ctx.setFillColor(ink.alpha(0.78))
        ctx.move(to: CGPoint(x: cx, y: 110))
        ctx.addLine(to: CGPoint(x: cx - 18, y: 74))
        ctx.addLine(to: CGPoint(x: cx + 18, y: 74))
        ctx.closePath()
        ctx.fillPath()

    case .nanjingPress:
        // Academic editorial band + crisp Songti (#09 难逃单调, #28 消费社会, #31, #32)
        if s.topBandH > 0 { drawTopBand(ctx, height: s.topBandH, color: acc.cg) }
        drawRule(ctx, yTop: s.topBandH + 56, width: 120, color: acc.cg, thickness: 4)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: s.topBandH + 150, fontName: titleFont, fontSize: tSize, step: tStep, color: ink.cg)
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1220, angleDeg: -90, fontName: "Georgia", fontSize: 20, color: ink.alpha(0.5), tracking: 1.5)
        }
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1470, fontName: subFont, fontSize: 26, step: 33, color: ink.alpha(0.8))
        if s.botBandH > 0 {
            drawBotBand(ctx, height: s.botBandH, color: acc.cg)
            let pStep: CGFloat = 25
            let pH = CGFloat(s.publisher.count) * pStep
            let pStart = CGFloat(H) - s.botBandH + max(18, (s.botBandH - pH) / 2)
            let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: pStart, fontName: subFont, fontSize: 22, step: pStep, color: RGB("#FFFFFF").alpha(0.95))
        } else {
            let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 1985, fontName: subFont, fontSize: 23, step: 28, color: ink.alpha(0.82))
        }

    case .taiwanBiz:
        // CommonWealth 天下雜誌 — clean continuous spine without top color block
        drawCentered(ctx, text: "CW", xCenter: cx, yTop: 92, fontName: "HelveticaNeue-Bold", fontSize: 38, color: acc.cg, tracking: 2)
        drawCentered(ctx, text: "天下雜誌", xCenter: cx, yTop: 152, fontName: "PingFangSC-Medium", fontSize: 22, color: ink.alpha(0.76), tracking: 3)
        drawRule(ctx, yTop: 218, width: 56, color: acc.cg, thickness: 3.5)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 360, fontName: "STSongti-SC-Bold", fontSize: tSize, step: tStep, color: ink.cg)
        drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 1260, angleDeg: -90, fontName: "HelveticaNeue", fontSize: 20, color: ink.alpha(0.55), tracking: 1.2)
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1520, fontName: "PingFangSC-Regular", fontSize: 27, step: 34, color: ink.alpha(0.82))
        if s.botBandH > 0 { drawBotBand(ctx, height: s.botBandH, color: acc.cg) }

    case .techModern:
        // Contemporary tech/design press — clean continuous spine with subtle accent hairline (no pasted color blocks!)
        if !s.enTag.isEmpty {
            drawRotated(ctx, text: s.enTag, xCenter: cx, yCenterTop: 220, angleDeg: -90, fontName: "HelveticaNeue-Bold", fontSize: 21, color: acc.cg, tracking: 2.2)
        }
        drawRule(ctx, yTop: 400, width: 72, color: acc.cg, thickness: 4)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 490, fontName: "PingFangSC-Semibold", fontSize: tSize, step: tStep, color: ink.cg)
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 1440, fontName: "PingFangSC-Regular", fontSize: 26, step: 34, color: ink.alpha(0.78))
        drawRule(ctx, yTop: 1930, width: 52, color: acc.alpha(0.7), thickness: 3)
        let _ = drawVertical(ctx, text: s.publisher, xCenter: cx, yTopStart: 1975, fontName: "PingFangSC-Medium", fontSize: 22, step: 27, color: ink.alpha(0.82))

    case .commercialPress:
        // 商务印书馆 two-tone cream top + deep emerald green cloth bottom (#46 乌托邦年代!)
        drawTopBand(ctx, height: 820, color: RGB("#F4EBD3").cg)
        // Double ornamental green rule at top
        drawRule(ctx, yTop: 54, width: CGFloat(W), color: acc.cg, thickness: 6)
        drawRule(ctx, yTop: 72, width: CGFloat(W), color: acc.cg, thickness: 2)
        drawRule(ctx, yTop: 820, width: CGFloat(W), color: RGB("#C6B27A").cg, thickness: 6)
        let _ = drawVertical(ctx, text: s.title, xCenter: cx, yTopStart: 150, fontName: "STSongti-SC-Bold", fontSize: 82, step: 102, color: acc.cg)
        drawCentered(ctx, text: "1968—1969", xCenter: cx, yTop: 725, fontName: "Georgia", fontSize: 26, color: acc.cg, tracking: 1)
        let _ = drawVertical(ctx, text: s.author, xCenter: cx, yTopStart: 960, fontName: "STSongti-SC-Regular", fontSize: 28, step: 36, color: RGB("#E6D39A").cg)
        let _ = drawVertical(ctx, text: "商务印书馆", xCenter: cx, yTopStart: 1930, fontName: "STSongti-SC-Bold", fontSize: 29, step: 36, color: RGB("#E6D39A").cg)
    }

    saveJPEG(ctx, to: "\(ROOT)/assets/covers/\(s.slug)/spine.jpg")
}

let specs: [SpineSpec] = [
    // #03 反穀 (Taiwan 麥田出版 — crisp white & stark black Songti)
    SpineSpec(id: 3, slug: "03_against_the_grain", style: .ryefield, bgHex: "#F5F4F0", inkHex: "#141414", accentHex: "#B56A30", title: "反穀", subtitle: "早期國家的深層歷史", author: "詹姆斯·斯科特 著", publisher: "麥田出版", isSerif: true, enTag: "AGAINST THE GRAIN", topBandH: 0, botBandH: 0),
    // #07 意义革命 (CITIC warm ivory matching real cover!)
    SpineSpec(id: 7, slug: "07_meaning_revolution", style: .citicBold, bgHex: "#F6EFE2", inkHex: "#1D1916", accentHex: "#C62820", title: "意义革命", subtitle: "", author: "弗雷德·考夫曼 著", publisher: "中信出版集团", isSerif: false, enTag: "MEANING", topBandH: 0, botBandH: 0),
    // #09 难逃单调 (Nanjing Univ Press pastel lilac continuous spine)
    SpineSpec(id: 9, slug: "09_monoculture", style: .nanjingPress, bgHex: "#ECE8F5", inkHex: "#1F2333", accentHex: "#5C5B9E", title: "难逃单调", subtitle: "", author: "F·S·迈克尔斯 著", publisher: "南京大学出版社", isSerif: true, enTag: "MONOCULTURE", topBandH: 0, botBandH: 0),
    // #11 人的行为 (Shanghai Sanlian matte black cloth + gold foil — matched to Kongfz real photo!)
    SpineSpec(id: 11, slug: "11_human_action", style: .shanghaiSanlian, bgHex: "#1E2126", inkHex: "#E8DEC5", accentHex: "#D4B06A", title: "人的行为", subtitle: "", author: "路德维希·冯·米塞斯 著", publisher: "上海世纪出版", isSerif: true, enTag: "HUMAN ACTION", topBandH: 0, botBandH: 0),
    // #12 货币的非国家化 (New Star Press crisp continuous white spine)
    SpineSpec(id: 12, slug: "12_denationalisation_of_money", style: .newStar, bgHex: "#F3F2EE", inkHex: "#1A211C", accentHex: "#2A4D3E", title: "货币的非国家化", subtitle: "", author: "弗里德里希·哈耶克 著", publisher: "新星出版社", isSerif: true, enTag: "DENATIONALISATION", topBandH: 0, botBandH: 0),
    // #13 复杂 (Hunan Tech First Push — crisp Swiss white matching新版封面!)
    SpineSpec(id: 13, slug: "13_complexity", style: .firstPush, bgHex: "#F4F7F5", inkHex: "#125E34", accentHex: "#128246", title: "复杂", subtitle: "探索复杂系统的奥秘", author: "梅拉妮·米歇尔 著", publisher: "湖南科学技术出版社", isSerif: true, enTag: "COMPLEXITY", topBandH: 0, botBandH: 0),
    // #14 混沌 (Hunan Tech First Push — matte black continuous spine matched to Kongfz real photo!)
    SpineSpec(id: 14, slug: "14_chaos", style: .firstPush, bgHex: "#16181E", inkHex: "#F2EFE8", accentHex: "#4EBDF2", title: "混沌", subtitle: "开创新科学", author: "詹姆斯·格雷克 著", publisher: "湖南科学技术出版社", isSerif: true, enTag: "CHAOS", topBandH: 0, botBandH: 0),
    // #15 狂热分子 (Guangxi Normal Idealist — warm ivory + `i` — matched to Kongfz real photo!)
    SpineSpec(id: 15, slug: "15_true_believer", style: .idealist, bgHex: "#F5F2EA", inkHex: "#1C1A18", accentHex: "#9C2F2B", title: "狂热分子", subtitle: "", author: "埃里克·霍弗 著", publisher: "广西师范大学出版社", isSerif: true, enTag: "THE TRUE BELIEVER", topBandH: 0, botBandH: 0),
    // #16 人为何物 (CITIC pale ice-blue continuous spine matched to Kongfz real photo!)
    SpineSpec(id: 16, slug: "16_what_is_man", style: .citicClassic, bgHex: "#DCE5EC", inkHex: "#1A2535", accentHex: "#355C8C", title: "人为何物", subtitle: "进化的逻辑", author: "王一江 著", publisher: "中信出版集团", isSerif: true, enTag: "", topBandH: 0, botBandH: 0),
    // #17 公正 (CITIC vibrant crimson red continuous spine)
    SpineSpec(id: 17, slug: "17_justice", style: .citicClassic, bgHex: "#C62828", inkHex: "#FAF7F2", accentHex: "#F5DCD8", title: "公正", subtitle: "该如何做是好", author: "迈克尔·桑德尔 著", publisher: "中信出版集团", isSerif: true, enTag: "JUSTICE", topBandH: 0, botBandH: 0),
    // #20 Innovation and Its Enemies (Oxford Univ Press — clean continuous white matching cover!)
    SpineSpec(id: 20, slug: "20_innovation_and_its_enemies", style: .englishWestern, bgHex: "#ECEFF4", inkHex: "#1A1B1E", accentHex: "#82141A", title: "INNOVATION AND ITS ENEMIES", subtitle: "", author: "Calestous Juma", publisher: "OXFORD\nUNIVERSITY PRESS", isSerif: true, enTag: "", topBandH: 0, botBandH: 0),
    // #21 創新的兩難 (Taiwan CommonWealth 天下雜誌 — clean continuous dark spine!)
    SpineSpec(id: 21, slug: "21_innovators_dilemma_tw", style: .taiwanBiz, bgHex: "#121520", inkHex: "#F4F6FA", accentHex: "#48C4E8", title: "創新的兩難", subtitle: "", author: "克雷頓·克里斯汀生 著", publisher: "天下雜誌", isSerif: true, enTag: "THE INNOVATOR'S DILEMMA", topBandH: 0, botBandH: 0),
    // #22 创新者的窘境 (CITIC crisp white continuous spine matching cover!)
    SpineSpec(id: 22, slug: "22_innovators_dilemma_cn", style: .citicBold, bgHex: "#F5F2EC", inkHex: "#172624", accentHex: "#18665C", title: "创新者的窘境", subtitle: "", author: "克里斯坦森 著", publisher: "中信出版集团", isSerif: false, enTag: "DILEMMA", topBandH: 0, botBandH: 0),
    // #23 The Innovation Illusion (Yale University Press — pure continuous canary yellow matching cover!)
    SpineSpec(id: 23, slug: "23_innovation_illusion", style: .englishWestern, bgHex: "#F5D619", inkHex: "#181818", accentHex: "#C42026", title: "THE INNOVATION ILLUSION", subtitle: "", author: "Erixon & Weigel", publisher: "YALE\nUNIVERSITY PRESS", isSerif: false, enTag: "", topBandH: 0, botBandH: 0),
    // #24 创新的神话 (Electronic Industry Press — warm parchment continuous spine!)
    SpineSpec(id: 24, slug: "24_myths_of_innovation", style: .techModern, bgHex: "#F3E8D5", inkHex: "#241911", accentHex: "#9A622E", title: "创新的神话", subtitle: "", author: "斯科特·别尔昆 著", publisher: "电子工业出版社", isSerif: false, enTag: "MYTHS", topBandH: 0, botBandH: 0),
    // #25 正序论 (CITIC royal cobalt continuous spine matching cover!)
    SpineSpec(id: 25, slug: "25_just_hierarchy", style: .citicClassic, bgHex: "#2F60C2", inkHex: "#F5F1E6", accentHex: "#E6DFD2", title: "正序论", subtitle: "平等、正义与秩序", author: "贝淡宁 汪沛 著", publisher: "中信出版集团", isSerif: true, enTag: "JUST HIERARCHY", topBandH: 0, botBandH: 0),
    // #26 经济演化 (CITIC soft wisteria-lavender continuous spine matching cover!)
    SpineSpec(id: 26, slug: "26_liu_yejin", style: .citicClassic, bgHex: "#B5B4D2", inkHex: "#21223E", accentHex: "#3C3E6B", title: "经济演化", subtitle: "探索一般演化范式", author: "刘业进 著", publisher: "中信出版集团", isSerif: true, enTag: "EVOLUTION", topBandH: 0, botBandH: 0),
    // #27 利益相关者 (CITIC pale sage-mint continuous spine matching cover!)
    SpineSpec(id: 27, slug: "27_stakeholder", style: .citicBold, bgHex: "#CBD9C3", inkHex: "#161F15", accentHex: "#355430", title: "利益相关者", subtitle: "", author: "克劳斯·施瓦布 著", publisher: "中信出版集团", isSerif: false, enTag: "STAKEHOLDER", topBandH: 0, botBandH: 0),
    // #28 消费社会 (Nanjing Univ Press stark warm off-white continuous spine matching QR cover!)
    SpineSpec(id: 28, slug: "28_consumer_society", style: .nanjingPress, bgHex: "#EFECE5", inkHex: "#141414", accentHex: "#242424", title: "消费社会", subtitle: "", author: "让·鲍德里亚 著", publisher: "南京大学出版社", isSerif: true, enTag: "LA SOCIETE", topBandH: 0, botBandH: 0),
    // #29 小狗钱钱 (Nanhai Publishing crisp cream continuous spine!)
    SpineSpec(id: 29, slug: "29_dog_called_money", style: .nanjingPress, bgHex: "#FAF3DC", inkHex: "#2A1B16", accentHex: "#A82464", title: "小狗钱钱", subtitle: "", author: "博多·舍费尔 著", publisher: "南海出版公司", isSerif: false, enTag: "MONEY", topBandH: 0, botBandH: 0),
    // #30 小岛经济学 (CITIC crisp white continuous spine!)
    SpineSpec(id: 30, slug: "30_how_an_economy_grows", style: .citicClassic, bgHex: "#F6F7FA", inkHex: "#163A6E", accentHex: "#1B5299", title: "小岛经济学", subtitle: "鱼、美元和经济的故事", author: "彼得·希夫 著", publisher: "中信出版集团", isSerif: false, enTag: "ECONOMY", topBandH: 0, botBandH: 0),
    // #31 牛奶可乐经济学 (Renmin Univ Press pure canary yellow continuous spine matching cover!)
    SpineSpec(id: 31, slug: "31_economic_naturalist", style: .nanjingPress, bgHex: "#F5CF24", inkHex: "#211512", accentHex: "#A6201B", title: "牛奶可乐经济学", subtitle: "", author: "罗伯特·弗兰克 著", publisher: "中国人民大学出版社", isSerif: false, enTag: "NATURALIST", topBandH: 0, botBandH: 0),
    // #32 逻辑新引 (Shanghai Translation pure vivid marigold continuous spine matching cover!)
    SpineSpec(id: 32, slug: "32_logic_intro", style: .shanghaiSanlian, bgHex: "#F4C21A", inkHex: "#23262C", accentHex: "#1D1F24", title: "逻辑新引", subtitle: "", author: "殷海光 著", publisher: "上海译文出版社", isSerif: true, enTag: "LOGIC", topBandH: 0, botBandH: 0),
    // #33 破圈 (CITIC crisp white continuous spine!)
    SpineSpec(id: 33, slug: "33_breaking_out", style: .citicBold, bgHex: "#F6F8F2", inkHex: "#1A2918", accentHex: "#6EAA24", title: "破圈", subtitle: "", author: "顾及 著", publisher: "中信出版集团", isSerif: false, enTag: "BREAK OUT", topBandH: 0, botBandH: 0),
    // #34 钓愚 (CITIC butter-parchment continuous spine matching cover!)
    SpineSpec(id: 34, slug: "34_phishing_for_phools", style: .citicBold, bgHex: "#EFE2A8", inkHex: "#241E18", accentHex: "#9C342B", title: "钓愚", subtitle: "", author: "阿克洛夫 席勒 著", publisher: "中信出版集团", isSerif: false, enTag: "PHISHING", topBandH: 0, botBandH: 0),
    // #35 必然 (Electronic Industry Press cool steel-white continuous spine!)
    SpineSpec(id: 35, slug: "35_the_inevitable", style: .techModern, bgHex: "#E6EEF3", inkHex: "#181C20", accentHex: "#C62826", title: "必然", subtitle: "", author: "凯文·凯利 著", publisher: "电子工业出版社", isSerif: false, enTag: "INEVITABLE", topBandH: 0, botBandH: 0),
    // #36 失控 (New Star Press crisp matte light-gray honeycomb continuous spine!)
    SpineSpec(id: 36, slug: "36_out_of_control", style: .newStar, bgHex: "#ECEEEB", inkHex: "#1D2024", accentHex: "#E0A822", title: "失控", subtitle: "", author: "凯文·凯利 著", publisher: "新星出版社", isSerif: false, enTag: "OUT OF CONTROL", topBandH: 0, botBandH: 0),
    // #37 科技想要什么 (CITIC deep plum-black continuous spine matching cover!)
    SpineSpec(id: 37, slug: "37_what_technology_wants", style: .citicClassic, bgHex: "#281A2C", inkHex: "#F3F1EB", accentHex: "#C9DE66", title: "科技想要什么", subtitle: "", author: "凯文·凯利 著", publisher: "中信出版集团", isSerif: false, enTag: "TECHNOLOGY", topBandH: 0, botBandH: 0),
    // #38 未来简史 (CITIC iconic warm pearl-white continuous spine!)
    SpineSpec(id: 38, slug: "38_homo_deus", style: .citicClassic, bgHex: "#F3F0E8", inkHex: "#1A1816", accentHex: "#B89048", title: "未来简史", subtitle: "从智人到智神", author: "尤瓦尔·赫拉利 著", publisher: "中信出版集团", isSerif: true, enTag: "HOMO DEUS", topBandH: 0, botBandH: 0),
    // #39 娱乐至死 (CITIC deep vintage burgundy continuous spine matching cover!)
    SpineSpec(id: 39, slug: "39_amusing_ourselves_to_death", style: .citicClassic, bgHex: "#4B222A", inkHex: "#F4E4D8", accentHex: "#D47A76", title: "娱乐至死", subtitle: "", author: "尼尔·波兹曼 著", publisher: "中信出版集团", isSerif: true, enTag: "AMUSING", topBandH: 0, botBandH: 0),
    // #41 思考，快与慢 (CITIC pure white continuous spine!)
    SpineSpec(id: 41, slug: "41_thinking_fast_and_slow", style: .citicClassic, bgHex: "#F7F6F3", inkHex: "#161616", accentHex: "#D46A22", title: "思考，快与慢", subtitle: "", author: "丹尼尔·卡尼曼 著", publisher: "中信出版集团", isSerif: false, enTag: "FAST & SLOW", topBandH: 0, botBandH: 0),
    // #42 The Sovereign Individual (Touchstone — clean continuous ocean-navy spine!)
    SpineSpec(id: 42, slug: "42_sovereign_individual", style: .englishWestern, bgHex: "#113A54", inkHex: "#F7F3EA", accentHex: "#F09432", title: "THE SOVEREIGN INDIVIDUAL", subtitle: "", author: "Davidson & Rees-Mogg", publisher: "TOUCHSTONE", isSerif: true, enTag: "", topBandH: 0, botBandH: 0),
    // #43 六论自发性 (Guangxi Normal Idealist stone-gray + magenta `i` matching cover!)
    SpineSpec(id: 43, slug: "43_two_cheers_for_anarchism", style: .idealist, bgHex: "#A4A7A2", inkHex: "#1B1B1B", accentHex: "#C9126E", title: "六论自发性", subtitle: "", author: "詹姆斯·斯科特 著", publisher: "广西师范大学出版社", isSerif: true, enTag: "ANARCHISM", topBandH: 0, botBandH: 0),
    // #44 暴力拓扑学 (CITIC warm terracotta continuous spine!)
    SpineSpec(id: 44, slug: "44_topology_of_violence", style: .citicClassic, bgHex: "#B56E3E", inkHex: "#FAF5EE", accentHex: "#241913", title: "暴力拓扑学", subtitle: "", author: "韩炳哲 著", publisher: "中信出版集团", isSerif: true, enTag: "VIOLENCE", topBandH: 0, botBandH: 0),
    // #46 乌托邦年代 (商务印书馆 authentic cream top + deep emerald green cloth — genuinely exists on the physical book!)
    SpineSpec(id: 46, slug: "46_age_of_utopia", style: .commercialPress, bgHex: "#225B3A", inkHex: "#E6D39A", accentHex: "#1C4F32", title: "乌托邦年代", subtitle: "", author: "让-克劳德·卡里耶尔 著", publisher: "商务印书馆", isSerif: true, enTag: "", topBandH: 820, botBandH: 0),
    // #47 为什么数据会说谎 (CITIC crisp white continuous spine!)
    SpineSpec(id: 47, slug: "47_why_data_lies", style: .citicBold, bgHex: "#F7F6F4", inkHex: "#171719", accentHex: "#D12B2B", title: "为什么数据会说谎", subtitle: "", author: "彼得·施莱弗斯 著", publisher: "中信出版集团", isSerif: false, enTag: "BAD DATA", topBandH: 0, botBandH: 0),
    // #48 谁说商业直觉是天生的 (CITIC pastel blush-rose continuous spine!)
    SpineSpec(id: 48, slug: "48_wired_to_care", style: .citicClassic, bgHex: "#ECD2DA", inkHex: "#261820", accentHex: "#8F2D56", title: "谁说商业直觉是天生的", subtitle: "", author: "戴夫·帕特奈克 著", publisher: "中信出版集团", isSerif: false, enTag: "WIRED TO CARE", topBandH: 0, botBandH: 0),
    // #49 认知觉醒 (Posts & Telecom crisp white continuous spine matching cover!)
    SpineSpec(id: 49, slug: "49_cognitive_awakening", style: .techModern, bgHex: "#F6F4EF", inkHex: "#161B24", accentHex: "#154A96", title: "认知觉醒", subtitle: "", author: "周岭 著", publisher: "人民邮电出版社", isSerif: false, enTag: "COGNITIVE", topBandH: 0, botBandH: 0),
    // #50 Eurotrash (Broadside — pure continuous EU royal blue matching cover, zero red bands!)
    SpineSpec(id: 50, slug: "50_eurotrash", style: .englishWestern, bgHex: "#125699", inkHex: "#FAF9F5", accentHex: "#FCE03A", title: "EUROTRASH", subtitle: "", author: "David Harsanyi", publisher: "BROADSIDE\nBOOKS", isSerif: false, enTag: "", topBandH: 0, botBandH: 0),
]

for spec in specs {
    renderSpine(spec)
}
print("Rendered \(specs.count) press-grade authentic publisher spines (260x2340)!")
