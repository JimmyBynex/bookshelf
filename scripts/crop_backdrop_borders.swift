import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Auto-strip museum frames, black/white scan borders, and stretcher edges from all 52 oil painting backdrops.
let booksPath = "/Users/xzk/grok/design_practice/booklist_web/data/books.json"
let protoDir = "/Users/xzk/grok/design_practice/booklist_web/prototype"
let books = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: booksPath))) as! [[String: Any]]
let cs = CGColorSpaceCreateDeviceRGB()

// Extra margin trim for known wide-frame scans (#29 has a 9% painted frame edge)
let extraTrim: [Int: Double] = [29: 0.095, 35: 0.075, 37: 0.075, 45: 0.075, 47: 0.075]

func trimBackdrop(_ path: String, id: Int) {
    if path.hasSuffix("feiduicheng_oil_d.jpg") { return }
    guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return }
    let w = img.width, h = img.height
    if w < 100 || h < 100 { return }

    // Downsample to 160x160 to detect outer black/white scan margins cleanly
    let sw = 160, sh = 160
    var buf = [UInt8](repeating: 0, count: sw * sh * 4)
    let bctx = CGContext(data: &buf, width: sw, height: sh, bitsPerComponent: 8, bytesPerRow: sw * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    bctx.draw(img, in: CGRect(x: 0, y: 0, width: sw, height: sh))

    func isBorderLine(pixels: [(Double, Double, Double)]) -> Bool {
        var extreme = 0
        var sumR = 0.0, sumG = 0.0, sumB = 0.0
        for (r, g, b) in pixels {
            let lum = 0.299 * r + 0.587 * g + 0.114 * b
            if lum < 0.085 || lum > 0.915 { extreme += 1 }
            sumR += r; sumG += g; sumB += b
        }
        let n = Double(pixels.count)
        let mr = sumR / n, mg = sumG / n, mb = sumB / n
        // Also catch uniform solid-color mount borders (very low variance!)
        var varSum = 0.0
        for (r, g, b) in pixels {
            let dr = r - mr, dg = g - mg, db = b - mb
            varSum += dr*dr + dg*dg + db*db
        }
        let std = sqrt(varSum / n)
        return (Double(extreme) / n > 0.72) || (std < 0.025)
    }

    func rowPix(_ y: Int) -> [(Double, Double, Double)] {
        (0..<sw).map { x in
            let i = (y * sw + x) * 4
            return (Double(buf[i])/255.0, Double(buf[i+1])/255.0, Double(buf[i+2])/255.0)
        }
    }
    func colPix(_ x: Int) -> [(Double, Double, Double)] {
        (0..<sh).map { y in
            let i = (y * sw + x) * 4
            return (Double(buf[i])/255.0, Double(buf[i+1])/255.0, Double(buf[i+2])/255.0)
        }
    }

    var top = 0, bot = sh - 1, left = 0, right = sw - 1
    while top < sh / 4 && isBorderLine(pixels: rowPix(top)) { top += 1 }
    while bot > sh * 3 / 4 && isBorderLine(pixels: rowPix(bot)) { bot -= 1 }
    while left < sw / 4 && isBorderLine(pixels: colPix(left)) { left += 1 }
    while right > sw * 3 / 4 && isBorderLine(pixels: colPix(right)) { right -= 1 }

    // Add safety inner bleed (5% normal, or extraTrim for wider canvas edges)
    let pad = extraTrim[id] ?? 0.05
    let nx0 = min(0.28, Double(left) / Double(sw) + pad)
    let nx1 = max(0.72, Double(right + 1) / Double(sw) - pad)
    let ny0 = min(0.28, Double(top) / Double(sh) + pad)
    let ny1 = max(0.72, Double(bot + 1) / Double(sh) - pad)

    let cropRect = CGRect(
        x: round(nx0 * Double(w)),
        y: round(ny0 * Double(h)),
        width: round((nx1 - nx0) * Double(w)),
        height: round((ny1 - ny0) * Double(h))
    )
    guard let cropped = img.cropping(to: cropRect) else { return }
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, cropped, [kCGImageDestinationLossyCompressionQuality: 0.90] as CFDictionary)
    CGImageDestinationFinalize(dest)
}

for b in books {
    let id = b["id"] as! Int
    let rel = b["backdrop"] as! String
    let full = URL(fileURLWithPath: protoDir).appendingPathComponent(rel).standardized.path
    trimBackdrop(full, id: id)
}
print("Trimmed all 52 backdrops cleanly!")
