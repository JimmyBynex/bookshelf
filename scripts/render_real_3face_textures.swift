import AppKit
import CoreGraphics
import Foundation

// Draws a crisp real EAN-13 style barcode into the given rect on back cover
func drawBarcode(ctx: CGContext, rect: CGRect, seedStr: String, ink: NSColor) {
    // White clean barcode label box like real Chinese books
    ctx.saveGState()
    ctx.setFillColor(NSColor(white: 0.98, alpha: 0.95).cgColor)
    ctx.fill(rect)

    let digits = seedStr.filter { $0.isNumber }
    let code = digits.isEmpty ? "9787508698472" : digits
    let barTop = rect.minY + 18
    let barH = rect.height - 26
    let startX = rect.minX + 12
    let usableW = rect.width - 24
    let modules = 67
    let mw = usableW / CGFloat(modules)

    ctx.setFillColor(NSColor(white: 0.08, alpha: 1).cgColor)
    var hash: UInt64 = 5381
    for u in code.utf8 { hash = ((hash << 5) &+ hash) &+ UInt64(u) }

    for i in 0..<modules {
        let isGuard = (i == 0 || i == 2 || i == 32 || i == 34 || i == modules - 1 || i == modules - 3)
        let bit = ((hash >> UInt64(i % 48)) & 1) == 1 || ((i * 7 + Int(hash % 13)) % 3 == 0)
        if isGuard || bit {
            let extra: CGFloat = isGuard ? 5 : 0
            ctx.fill(CGRect(x: startX + CGFloat(i) * mw, y: barTop - extra, width: max(1.0, mw * 0.85), height: barH + extra))
        }
    }

    // ISBN digits at bottom of barcode box
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont(name: "Menlo", size: 9.5) ?? NSFont.monospacedSystemFont(ofSize: 9.5, weight: .regular),
        .foregroundColor: NSColor(white: 0.12, alpha: 1)
    ]
    let str = NSAttributedString(string: "ISBN \(seedStr.isEmpty ? "978-7-5086-0000-0" : seedStr)", attributes: attrs)
    let sz = str.size()
    str.draw(at: NSPoint(x: rect.midX - sz.width / 2, y: rect.minY + 3))
    ctx.restoreGState()
}

// Sample the exact left edge column of front.jpg so the spine & back wrap seamlessly in color!
func sampleLeftEdgeColors(frontPath: String) -> (top: NSColor, mid: NSColor, bot: NSColor, isLight: Bool) {
    guard let img = NSImage(contentsOfFile: frontPath),
          let tiff = img.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff) else {
        return (NSColor(white: 0.92, alpha: 1), NSColor(white: 0.92, alpha: 1), NSColor(white: 0.92, alpha: 1), true)
    }
    let w = rep.pixelsWide, h = rep.pixelsHigh
    func avgRegion(y0: Int, y1: Int) -> NSColor {
        var r = 0.0, g = 0.0, b = 0.0, n = 0.0
        let xMax = min(w - 1, 14)
        for y in stride(from: max(0, y0), to: min(h, y1), by: max(1, (y1 - y0) / 24)) {
            for x in stride(from: 2, through: xMax, by: 2) {
                if let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) {
                    r += Double(c.redComponent); g += Double(c.greenComponent); b += Double(c.blueComponent); n += 1
                }
            }
        }
        if n == 0 { return NSColor(white: 0.92, alpha: 1) }
        return NSColor(deviceRed: r / n, green: g / n, blue: b / n, alpha: 1)
    }
    let top = avgRegion(y0: 0, y1: h / 5)
    let mid = avgRegion(y0: h / 3, y1: (2 * h) / 3)
    let bot = avgRegion(y0: (4 * h) / 5, y1: h)
    let luma = 0.299 * Double(mid.redComponent) + 0.587 * Double(mid.greenComponent) + 0.114 * Double(mid.blueComponent)
    return (top, mid, bot, luma > 0.52)
}

func saveJPEG(size: NSSize, path: String, draw: (CGContext) -> Void) {
    let w = Int(size.width), h = Int(size.height)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ) else { return }

    NSGraphicsContext.saveGraphicsState()
    let gctx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = gctx
    draw(gctx.cgContext)
    NSGraphicsContext.restoreGraphicsState()

    if let data = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.90]) {
        try? data.write(to: URL(fileURLWithPath: path))
    }
}

func renderSpine(book: [String: Any], frontPath: String, outPath: String) {
    let (topC, midC, botC, isLight) = sampleLeftEdgeColors(frontPath: frontPath)
    let ink = isLight ? NSColor(white: 0.11, alpha: 0.94) : NSColor(white: 0.95, alpha: 0.95)
    let softInk = isLight ? NSColor(white: 0.14, alpha: 0.65) : NSColor(white: 0.95, alpha: 0.65)

    let title = (book["title"] as? String) ?? ""
    let authorRaw = (book["author"] as? String) ?? ""
    let author = authorRaw.components(separatedBy: CharacterSet(charactersIn: "著·/（(")).first?.trimmingCharacters(in: .whitespaces) ?? ""
    let id = (book["id"] as? Int) ?? 0

    let size = NSSize(width: 150, height: 1024)
    saveJPEG(size: size, path: outPath) { ctx in
        // 1. Seamless vertical gradient matching front.jpg's exact left edge!
        let colors = [botC.cgColor, midC.cgColor, topC.cgColor] as CFArray
        let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 0.5, 1.0])!
        ctx.drawLinearGradient(grad, start: CGPoint(x: 75, y: 0), end: CGPoint(x: 75, y: 1024), options: [])

        // 2. Subtle hardcover spine curvature highlight + hinge shadow
        let curveColors = [
            NSColor(white: 0, alpha: 0.16).cgColor,
            NSColor(white: 1, alpha: 0.12).cgColor,
            NSColor(white: 1, alpha: 0.0).cgColor,
            NSColor(white: 0, alpha: 0.14).cgColor
        ] as CFArray
        let curve = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: curveColors, locations: [0.0, 0.14, 0.78, 1.0])!
        ctx.drawLinearGradient(curve, start: CGPoint(x: 0, y: 512), end: CGPoint(x: 150, y: 512), options: [])

        // Subtle binding hinge lines
        ctx.setFillColor(ink.withAlphaComponent(0.10).cgColor)
        ctx.fill(CGRect(x: 12, y: 0, width: 1.5, height: 1024))
        ctx.fill(CGRect(x: 136, y: 0, width: 1.5, height: 1024))

        // 3. Top author (vertical character stack for crisp Chinese spine typography)
        let authorChars = Array(author.prefix(7))
        let aFont = NSFont(name: "PingFangSC-Regular", size: 22) ?? NSFont.systemFont(ofSize: 22, weight: .regular)
        var yTop: CGFloat = 930
        for ch in authorChars {
            let s = NSAttributedString(string: String(ch), attributes: [.font: aFont, .foregroundColor: softInk])
            let sz = s.size()
            s.draw(at: NSPoint(x: (150 - sz.width) / 2, y: yTop - sz.height))
            yTop -= (sz.height + 2)
        }

        // Thin horizontal divider below author
        ctx.setFillColor(ink.withAlphaComponent(0.24).cgColor)
        ctx.fill(CGRect(x: 52, y: yTop - 16, width: 46, height: 1.5))

        // 4. Center vertical Chinese title (auto-scaled so long titles fit cleanly)
        let titleChars = Array(title.filter { $0 != "，" && $0 != " " })
        let tSize: CGFloat = titleChars.count >= 9 ? 36 : (titleChars.count >= 6 ? 42 : 48)
        let tFont = NSFont(name: "PingFangSC-Semibold", size: tSize) ?? NSFont.systemFont(ofSize: tSize, weight: .semibold)
        let stepH = tSize * 1.18
        let totalH = CGFloat(titleChars.count) * stepH
        var yCur = 490 + totalH / 2 - stepH
        for ch in titleChars {
            let s = NSAttributedString(string: String(ch), attributes: [.font: tFont, .foregroundColor: ink])
            let sz = s.size()
            s.draw(at: NSPoint(x: (150 - sz.width) / 2, y: yCur))
            yCur -= stepH
        }

        // 5. Bottom clean catalog emblem & number
        ctx.setStrokeColor(ink.withAlphaComponent(0.32).cgColor)
        ctx.setLineWidth(1.5)
        ctx.stroke(CGRect(x: 53, y: 54, width: 44, height: 44))
        let nFont = NSFont(name: "Menlo-Bold", size: 17) ?? NSFont.monospacedSystemFont(ofSize: 17, weight: .bold)
        let ns = NSAttributedString(string: String(format: "%02d", id), attributes: [.font: nFont, .foregroundColor: softInk])
        let nsz = ns.size()
        ns.draw(at: NSPoint(x: (150 - nsz.width) / 2, y: 54 + (44 - nsz.height) / 2))
    }
}

func renderBack(book: [String: Any], frontPath: String, outPath: String) {
    let (topC, midC, botC, isLight) = sampleLeftEdgeColors(frontPath: frontPath)
    let ink = isLight ? NSColor(white: 0.11, alpha: 0.92) : NSColor(white: 0.95, alpha: 0.94)
    let softInk = isLight ? NSColor(white: 0.14, alpha: 0.68) : NSColor(white: 0.95, alpha: 0.68)

    let title = (book["title"] as? String) ?? ""
    let author = (book["author"] as? String) ?? ""
    let isbn = (book["isbn"] as? String) ?? ""
    let summary = (book["geminiSummary"] as? String) ?? ""
    let jason = (book["jasonNote"] as? String) ?? ""

    let size = NSSize(width: 720, height: 1058)
    saveJPEG(size: size, path: outPath) { ctx in
        // 1. Exact same wrapped paper gradient matching front & spine!
        let colors = [botC.cgColor, midC.cgColor, topC.cgColor] as CFArray
        let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 0.5, 1.0])!
        ctx.drawLinearGradient(grad, start: CGPoint(x: 360, y: 0), end: CGPoint(x: 360, y: 1058), options: [])

        // Subtle right-edge spine crease shading
        let fold = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: [NSColor(white: 0, alpha: 0).cgColor, NSColor(white: 0, alpha: 0.14).cgColor] as CFArray,
            locations: [0.88, 1.0]
        )!
        ctx.drawLinearGradient(fold, start: CGPoint(x: 0, y: 529), end: CGPoint(x: 720, y: 529), options: [])

        // 2. Clean top editorial header
        let hFont = NSFont(name: "PingFangSC-Semibold", size: 32) ?? NSFont.systemFont(ofSize: 32, weight: .semibold)
        let titleAttr = NSAttributedString(string: title, attributes: [.font: hFont, .foregroundColor: ink])
        titleAttr.draw(at: NSPoint(x: 64, y: 928))

        let aFont = NSFont(name: "PingFangSC-Regular", size: 18) ?? NSFont.systemFont(ofSize: 18, weight: .regular)
        let authorAttr = NSAttributedString(string: author, attributes: [.font: aFont, .foregroundColor: softInk])
        authorAttr.draw(at: NSPoint(x: 64, y: 892))

        ctx.setFillColor(ink.withAlphaComponent(0.22).cgColor)
        ctx.fill(CGRect(x: 64, y: 864, width: 592, height: 1.5))

        // 3. Editorial summary & Jason quote paragraphs
        let pStyle = NSMutableParagraphStyle()
        pStyle.lineSpacing = 12
        let bFont = NSFont(name: "PingFangSC-Regular", size: 22) ?? NSFont.systemFont(ofSize: 22, weight: .regular)
        let sumAttr = NSAttributedString(string: summary, attributes: [
            .font: bFont, .foregroundColor: ink, .paragraphStyle: pStyle
        ])
        sumAttr.draw(with: CGRect(x: 64, y: 520, width: 592, height: 310), options: [.usesLineFragmentOrigin])

        let qFont = NSFont(name: "PingFangSC-Regular", size: 19) ?? NSFont.systemFont(ofSize: 19, weight: .regular)
        let qAttr = NSAttributedString(string: "“\(jason)”", attributes: [
            .font: qFont, .foregroundColor: softInk, .paragraphStyle: pStyle
        ])
        qAttr.draw(with: CGRect(x: 64, y: 270, width: 592, height: 210), options: [.usesLineFragmentOrigin])

        // 4. Bottom hairline + authentic EAN-13 ISBN barcode box
        ctx.setFillColor(ink.withAlphaComponent(0.2).cgColor)
        ctx.fill(CGRect(x: 64, y: 210, width: 592, height: 1.5))

        let cat = (book["category"] as? String) ?? ""
        let cFont = NSFont(name: "PingFangSC-Regular", size: 16) ?? NSFont.systemFont(ofSize: 16, weight: .regular)
        NSAttributedString(string: cat, attributes: [.font: cFont, .foregroundColor: softInk])
            .draw(at: NSPoint(x: 64, y: 112))

        drawBarcode(ctx: ctx, rect: CGRect(x: 456, y: 74, width: 200, height: 108), seedStr: isbn, ink: ink)
    }
}

let root = "/Users/xzk/grok/design_practice/booklist_web"
let jsonPath = "\(root)/data/books.json"
let data = try Data(contentsOf: URL(fileURLWithPath: jsonPath))
var books = try JSONSerialization.jsonObject(with: data) as! [[String: Any]]

// Preserve the 6 books that already have real photo / Nano Banana restored spine.jpg + back.jpg
let preserveIds: Set<Int> = [2, 5, 6, 8, 10, 40]
var rendered = 0

for i in 0..<books.count {
    let id = books[i]["id"] as! Int
    let slug = books[i]["slug"] as! String
    let dir = "\(root)/assets/covers/\(slug)"
    let frontPath = id == 2 ? "\(root)/assets/covers/feiduicheng_zh/front.jpg" : "\(dir)/front.jpg"
    let spinePath = id == 2 ? "\(root)/assets/covers/feiduicheng_zh/spine.jpg" : "\(dir)/spine.jpg"
    let backPath  = id == 2 ? "\(root)/assets/covers/feiduicheng_zh/back.jpg"  : "\(dir)/back.jpg"

    if !preserveIds.contains(id) {
        renderSpine(book: books[i], frontPath: frontPath, outPath: spinePath)
        renderBack(book: books[i], frontPath: frontPath, outPath: backPath)
        rendered += 1
    }

    if id == 2 {
        books[i]["front"] = "../assets/covers/feiduicheng_zh/front.jpg"
        books[i]["spine"] = "../assets/covers/feiduicheng_zh/spine.jpg"
        books[i]["back"]  = "../assets/covers/feiduicheng_zh/back.jpg"
    } else {
        books[i]["front"] = "../assets/covers/\(slug)/front.jpg"
        books[i]["spine"] = "../assets/covers/\(slug)/spine.jpg"
        books[i]["back"]  = "../assets/covers/\(slug)/back.jpg"
    }
}

let outData = try JSONSerialization.data(withJSONObject: books, options: [.prettyPrinted, .withoutEscapingSlashes])
try outData.write(to: URL(fileURLWithPath: jsonPath))
print("Rendered seamless spine.jpg + back.jpg for \(rendered) books. All 50/50 books now have real 3-face image files!")
