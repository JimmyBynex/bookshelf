import AppKit
import Foundation

struct BookTheme: Codable {
    var ground: String
    var ink: String
    var spineBg: String?
    var spineInk: String?
}

func hexFromRGB(_ r: Double, _ g: Double, _ b: Double) -> String {
    let ri = max(0, min(255, Int(round(r * 255))))
    let gi = max(0, min(255, Int(round(g * 255))))
    let bi = max(0, min(255, Int(round(b * 255))))
    return String(format: "#%02X%02X%02X", ri, gi, bi)
}

func rgbToHSL(_ r: Double, _ g: Double, _ b: Double) -> (Double, Double, Double) {
    let mx = max(r, g, b), mn = min(r, g, b)
    let l = (mx + mn) / 2.0
    if mx == mn { return (0, 0, l) }
    let d = mx - mn
    let s = l > 0.5 ? d / (2.0 - mx - mn) : d / (mx + mn)
    var h = 0.0
    if mx == r { h = (g - b) / d + (g < b ? 6 : 0) }
    else if mx == g { h = (b - r) / d + 2 }
    else { h = (r - g) / d + 4 }
    return (h / 6.0, s, l)
}

func hslToRGB(_ h: Double, _ s: Double, _ l: Double) -> (Double, Double, Double) {
    if s == 0 { return (l, l, l) }
    func hue2rgb(_ p: Double, _ q: Double, _ t0: Double) -> Double {
        var t = t0
        if t < 0 { t += 1 }
        if t > 1 { t -= 1 }
        if t < 1/6 { return p + (q - p) * 6 * t }
        if t < 1/2 { return q }
        if t < 2/3 { return p + (q - p) * (2/3 - t) * 6 }
        return p
    }
    let q = l < 0.5 ? l * (1 + s) : l + s - l * s
    let p = 2 * l - q
    return (hue2rgb(p, q, h + 1/3), hue2rgb(p, q, h), hue2rgb(p, q, h - 1/3))
}

func processCover(rawPath: String, outPath: String) -> (String, String, String, String)? {
    guard let img = NSImage(contentsOfFile: rawPath),
          let tiff = img.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff) else { return nil }

    let w = rep.pixelsWide
    let h = rep.pixelsHigh
    if w < 50 || h < 50 { return nil }

    // 1. Detect white/near-white border padding (typical on 800x800 Dangdang squares)
    var minX = 0, maxX = w - 1, minY = 0, maxY = h - 1

    func colIsWhite(_ x: Int) -> Bool {
        var nonWhite = 0
        let step = max(1, h / 80)
        for y in stride(from: 0, to: h, by: step) {
            if let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) {
                if c.redComponent < 0.94 || c.greenComponent < 0.94 || c.blueComponent < 0.94 {
                    nonWhite += 1
                }
            }
        }
        return nonWhite < 4
    }

    func rowIsWhite(_ y: Int) -> Bool {
        var nonWhite = 0
        let step = max(1, w / 80)
        for x in stride(from: 0, to: w, by: step) {
            if let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) {
                if c.redComponent < 0.94 || c.greenComponent < 0.94 || c.blueComponent < 0.94 {
                    nonWhite += 1
                }
            }
        }
        return nonWhite < 4
    }

    while minX < w / 3 && colIsWhite(minX) { minX += 1 }
    while maxX > (2 * w) / 3 && colIsWhite(maxX) { maxX -= 1 }
    while minY < h / 4 && rowIsWhite(minY) { minY += 1 }
    while maxY > (3 * h) / 4 && rowIsWhite(maxY) { maxY -= 1 }

    // Trim 2px inward if cropped to remove hairline edge artifacts
    if minX > 2 { minX += 2 }
    if maxX < w - 3 { maxX -= 2 }
    if minY > 2 { minY += 2 }
    if maxY < h - 3 { maxY -= 2 }

    let cropW = max(50, maxX - minX + 1)
    let cropH = max(50, maxY - minY + 1)

    // Save cropped JPEG via CoreGraphics
    if let cg = rep.cgImage {
        let rect = CGRect(x: minX, y: minY, width: cropW, height: cropH)
        if let cropped = cg.cropping(to: rect) {
            let outRep = NSBitmapImageRep(cgImage: cropped)
            if let jpegData = outRep.representation(using: .jpeg, properties: [.compressionFactor: 0.88]) {
                try? jpegData.write(to: URL(fileURLWithPath: outPath))
            }
        }
    }

    // 2. Analyze color histogram inside cropped cover for Color Role Inversion
    var hueBuckets = [Int: (count: Double, r: Double, g: Double, b: Double, satSum: Double)]()
    var avgLumaSum = 0.0
    var totalSamples = 0.0
    let stepX = max(1, cropW / 48)
    let stepY = max(1, cropH / 64)

    for y in stride(from: minY, through: maxY, by: stepY) {
        for x in stride(from: minX, through: maxX, by: stepX) {
            guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
            let r = Double(c.redComponent), g = Double(c.greenComponent), b = Double(c.blueComponent)
            let (hVal, sVal, lVal) = rgbToHSL(r, g, b)
            avgLumaSum += lVal
            totalSamples += 1

            // Focus on meaningful chromatic pixels (skip pure paper white and pure ink black)
            if sVal > 0.16 && lVal > 0.10 && lVal < 0.88 {
                let bucket = Int(hVal * 24) % 24
                let weight = (0.4 + sVal * 1.4)
                let cur = hueBuckets[bucket] ?? (0, 0, 0, 0, 0)
                hueBuckets[bucket] = (cur.count + weight, cur.r + r * weight, cur.g + g * weight, cur.b + b * weight, cur.satSum + sVal * weight)
            }
        }
    }

    let avgLuma = totalSamples > 0 ? (avgLumaSum / totalSamples) : 0.5

    // Pick strongest chromatic accent hue from the book cover
    var groundHex = "#242A33"
    var inkHex = "#F5F1E8"
    var spineBgHex = "#2B323C"
    var spineInkHex = "#F0ECE4"

    if let best = hueBuckets.values.max(by: { $0.count < $1.count }), best.count > 12 {
        let br = best.r / best.count
        let bg = best.g / best.count
        let bb = best.b / best.count
        let (bh, bs, bl) = rgbToHSL(br, bg, bb)

        // Editorial Color Role Inversion:
        // Rich, refined architectural saturation & controlled depth (inspired by Stripe Press)
        let groundS = min(0.66, max(0.24, bs * 0.82))
        let groundL = min(0.32, max(0.18, bl < 0.35 ? max(0.19, bl * 0.92) : 0.28))
        let (gr, gg, gb) = hslToRGB(bh, groundS, groundL)
        groundHex = hexFromRGB(gr, gg, gb)

        // Warm archival ivory ink tinted faintly toward harmony with ground
        let (ir, ig, ib) = hslToRGB(bh, 0.22, 0.94)
        inkHex = hexFromRGB(ir, ig, ib)

        // Spine color: closer to actual cover tone so the shelf looks richly varied
        let spineS = min(0.58, max(0.18, bs * 0.78))
        let spineL = avgLuma > 0.62 ? min(0.84, max(0.74, avgLuma)) : min(0.42, max(0.22, bl))
        let (sr, sg, sb) = hslToRGB(bh, spineS, spineL)
        spineBgHex = hexFromRGB(sr, sg, sb)
        spineInkHex = spineL > 0.58 ? "#1B1A18" : "#F3EFE7"
    } else {
        // Monochrome / ink-black-and-white book
        if avgLuma > 0.6 {
            groundHex = "#1E2228"
            inkHex = "#F4F0E8"
            spineBgHex = "#E6E1D8"
            spineInkHex = "#1A1918"
        } else {
            groundHex = "#292624"
            inkHex = "#F2EDE4"
            spineBgHex = "#252423"
            spineInkHex = "#ECE7DF"
        }
    }

    return (groundHex, inkHex, spineBgHex, spineInkHex)
}

let root = "/Users/xzk/grok/design_practice/booklist_web"
let jsonPath = "\(root)/data/books.json"
let data = try Data(contentsOf: URL(fileURLWithPath: jsonPath))
var books = try JSONSerialization.jsonObject(with: data) as! [[String: Any]]

var processed = 0
for i in 0..<books.count {
    let id = books[i]["id"] as! Int
    let slug = books[i]["slug"] as! String
    if id == 2 {
        var theme = (books[i]["theme"] as? [String: Any]) ?? [:]
        theme["ground"] = "#9F3117"
        theme["ink"] = "#FAF5EB"
        theme["spineBg"] = "#ECE8E1"
        theme["spineInk"] = "#1A1918"
        books[i]["theme"] = theme
        processed += 1
        continue
    }

    let rawPath = "\(root)/assets/covers/\(slug)/front_raw.jpg"
    let outPath = "\(root)/assets/covers/\(slug)/front.jpg"
    if FileManager.default.fileExists(atPath: rawPath) {
        if let (g, ink, sbg, sink) = processCover(rawPath: rawPath, outPath: outPath) {
            books[i]["front"] = "../assets/covers/\(slug)/front.jpg"
            books[i]["theme"] = [
                "ground": g,
                "ink": ink,
                "spineBg": sbg,
                "spineInk": sink
            ]
            processed += 1
            print("[OK #\(String(format: "%02d", id))] \(slug) -> ground=\(g) ink=\(ink) spine=\(sbg)")
        }
    } else {
        print("[SKIP #\(String(format: "%02d", id))] missing front_raw.jpg")
    }
}

let outData = try JSONSerialization.data(withJSONObject: books, options: [.prettyPrinted, .withoutEscapingSlashes])
try outData.write(to: URL(fileURLWithPath: jsonPath))
print("Processed \(processed)/\(books.count) covers & themes.")
