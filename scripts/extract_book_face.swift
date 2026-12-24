import Foundation
import Vision
import CoreImage
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Usage:
//   extract_book_face <in> <out> auto <front|back|spine> [whiteBalance:0|1]
//   extract_book_face <in> <out> quad <tlx tly trx try blx bly brx bry (top-left normalized 0..1)> [whiteBalance:0|1]
let args = CommandLine.arguments
guard args.count >= 5 else {
    fputs("Usage: extract_book_face <in> <out> auto <front|back|spine> [wb] | quad tlx tly trx try blx bly brx bry [wb]\n", stderr)
    exit(1)
}
let inPath = args[1]
let outPath = args[2]
let cmd = args[3]

guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: inPath) as CFURL, nil),
      let cgImg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
    fputs("Failed to load \(inPath)\n", stderr)
    exit(1)
}

let ciImg = CIImage(cgImage: cgImg)
let W = CGFloat(cgImg.width)
let H = CGFloat(cgImg.height)
let ctx = CIContext(options: [.useSoftwareRenderer: false])

func polishPaper(_ img: CIImage, whiteBalance: Bool) -> CIImage {
    var out = img
    if whiteBalance {
        // Sample bright paper pixels (85th percentile luminance) to neutralize warm desk cast
        let extent = out.extent
        if let cg = ctx.createCGImage(out, from: extent) {
            let sw = 64, sh = 64
            let cs = CGColorSpaceCreateDeviceRGB()
            var buf = [UInt8](repeating: 0, count: sw * sh * 4)
            if let bctx = CGContext(data: &buf, width: sw, height: sh, bitsPerComponent: 8, bytesPerRow: sw * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
                bctx.draw(cg, in: CGRect(x: 0, y: 0, width: sw, height: sh))
                var samples: [(Double, Double, Double, Double)] = []
                for i in 0..<(sw * sh) {
                    let r = Double(buf[i*4]) / 255.0
                    let g = Double(buf[i*4+1]) / 255.0
                    let b = Double(buf[i*4+2]) / 255.0
                    let lum = 0.299 * r + 0.587 * g + 0.114 * b
                    samples.append((lum, r, g, b))
                }
                samples.sort { $0.0 < $1.0 }
                // Take top 75%..92% bright pixels (paper white, avoiding specular glare)
                let lo = Int(Double(samples.count) * 0.78)
                let hi = Int(Double(samples.count) * 0.94)
                var sr = 0.0, sg = 0.0, sb = 0.0
                for j in lo..<hi { sr += samples[j].1; sg += samples[j].2; sb += samples[j].3 }
                let n = Double(max(1, hi - lo))
                let pr = max(0.25, sr / n), pg = max(0.25, sg / n), pb = max(0.25, sb / n)
                // Gently bring paper white to ~0.955 neutral warm white
                let targetR = 0.955, targetG = 0.948, targetB = 0.935
                let kr = min(1.8, targetR / pr)
                let kg = min(1.8, targetG / pg)
                let kb = min(1.8, targetB / pb)
                out = out.applyingFilter("CIColorMatrix", parameters: [
                    "inputRVector": CIVector(x: kr, y: 0, z: 0, w: 0),
                    "inputGVector": CIVector(x: 0, y: kg, z: 0, w: 0),
                    "inputBVector": CIVector(x: 0, y: 0, z: kb, w: 0),
                    "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
                    "inputBiasVector": CIVector(x: 0, y: 0, z: 0, w: 0)
                ])
            }
        }
    }
    // Crisp print clarity
    out = out.applyingFilter("CIColorControls", parameters: ["inputContrast": 1.04])
    out = out.applyingFilter("CISharpenLuminance", parameters: ["inputSharpness": 0.42])
    return out
}

func saveJPEG(_ image: CIImage, to path: String) {
    let img = image.transformed(by: CGAffineTransform(translationX: -image.extent.origin.x, y: -image.extent.origin.y))
    guard let outCG = ctx.createCGImage(img, from: img.extent) else { exit(1) }
    let url = URL(fileURLWithPath: path) as CFURL
    guard let dest = CGImageDestinationCreateWithURL(url, UTType.jpeg.identifier as CFString, 1, nil) else { exit(1) }
    CGImageDestinationAddImage(dest, outCG, [kCGImageDestinationLossyCompressionQuality: 0.93] as CFDictionary)
    CGImageDestinationFinalize(dest)
    print("Saved \(outCG.width)x\(outCG.height) -> \(path)")
}

func warp(tl: CGPoint, tr: CGPoint, bl: CGPoint, br: CGPoint, wb: Bool) {
    let f = CIFilter(name: "CIPerspectiveCorrection")!
    f.setValue(ciImg, forKey: kCIInputImageKey)
    f.setValue(CIVector(cgPoint: tl), forKey: "inputTopLeft")
    f.setValue(CIVector(cgPoint: tr), forKey: "inputTopRight")
    f.setValue(CIVector(cgPoint: bl), forKey: "inputBottomLeft")
    f.setValue(CIVector(cgPoint: br), forKey: "inputBottomRight")
    guard let warped = f.outputImage else { exit(3) }
    saveJPEG(polishPaper(warped, whiteBalance: wb), to: outPath)
}

if cmd == "quad" {
    guard args.count >= 12 else { exit(1) }
    let v = (4..<12).map { Double(args[$0])! }
    let wb = (args.count >= 13 && args[12] == "1")
    // Convert top-left normalized coords to CoreImage bottom-left pixel coords
    let tl = CGPoint(x: v[0] * Double(W), y: (1.0 - v[1]) * Double(H))
    let tr = CGPoint(x: v[2] * Double(W), y: (1.0 - v[3]) * Double(H))
    let bl = CGPoint(x: v[4] * Double(W), y: (1.0 - v[5]) * Double(H))
    let br = CGPoint(x: v[6] * Double(W), y: (1.0 - v[7]) * Double(H))
    warp(tl: tl, tr: tr, bl: bl, br: br, wb: wb)
    exit(0)
}

let mode = args[4]
let wb = (args.count >= 6 && args[5] == "1")

if mode == "spine" {
    // Use Vision foreground mask (macOS 14+) or column contrast projection to find standing spine
    let req = VNDetectRectanglesRequest()
    req.maximumObservations = 8
    req.minimumConfidence = 0.25
    req.minimumAspectRatio = 0.03
    req.maximumAspectRatio = 0.30
    req.minimumSize = 0.20
    let handler = VNImageRequestHandler(cgImage: cgImg, options: [:])
    try? handler.perform([req])
    if let obs = req.results?.first {
        func pt(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * W, y: p.y * H) }
        func inset(_ a: CGPoint, toward b: CGPoint, by t: CGFloat) -> CGPoint {
            CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        }
        let tl0 = pt(obs.topLeft), tr0 = pt(obs.topRight), bl0 = pt(obs.bottomLeft), br0 = pt(obs.bottomRight)
        let tl = inset(inset(tl0, toward: tr0, by: 0.04), toward: bl0, by: 0.01)
        let tr = inset(inset(tr0, toward: tl0, by: 0.04), toward: br0, by: 0.01)
        let bl = inset(inset(bl0, toward: br0, by: 0.04), toward: tl0, by: 0.01)
        let br = inset(inset(br0, toward: bl0, by: 0.04), toward: tr0, by: 0.01)
        warp(tl: tl, tr: tr, bl: bl, br: br, wb: wb)
        exit(0)
    }
    fputs("Auto spine rect not found, use quad\n", stderr)
    exit(2)
} else {
    let req = VNDetectRectanglesRequest()
    req.maximumObservations = 6
    req.minimumConfidence = 0.4
    req.minimumAspectRatio = 0.45
    req.maximumAspectRatio = 0.95
    req.minimumSize = 0.30
    let handler = VNImageRequestHandler(cgImage: cgImg, options: [:])
    try handler.perform([req])
    guard let obs = req.results?.first else {
        fputs("Auto rect not found\n", stderr)
        exit(2)
    }
    func pt(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * W, y: p.y * H) }
    func inset(_ a: CGPoint, toward b: CGPoint, by t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }
    let tl0 = pt(obs.topLeft), tr0 = pt(obs.topRight), bl0 = pt(obs.bottomLeft), br0 = pt(obs.bottomRight)
    let tl = inset(inset(tl0, toward: tr0, by: 0.015), toward: bl0, by: 0.01)
    let tr = inset(inset(tr0, toward: tl0, by: 0.015), toward: br0, by: 0.01)
    let bl = inset(inset(bl0, toward: br0, by: 0.015), toward: tl0, by: 0.01)
    let br = inset(inset(br0, toward: bl0, by: 0.015), toward: tr0, by: 0.01)
    warp(tl: tl, tr: tr, bl: bl, br: br, wb: wb)
}
