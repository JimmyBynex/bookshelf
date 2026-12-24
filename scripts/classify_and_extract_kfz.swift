import Foundation
import Vision
import CoreImage
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Auto-classify & extract book faces from Kongfz photos using Apple Vision.
// Usage: kfz_extract <input.jpg> <output.jpg> <mode: rect|spine> [wb:0|1]
// Prints JSON line: {"ok":true,"w":...,"h":...,"aspect":...}
let args = CommandLine.arguments
guard args.count >= 4 else {
    fputs("Usage: kfz_extract <in> <out> <rect|spine> [wb]\n", stderr)
    exit(1)
}
let inPath = args[1]
let outPath = args[2]
let mode = args[3]
let wb = (args.count >= 5 && args[4] == "1")

guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: inPath) as CFURL, nil),
      let cgImg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
    print("{\"ok\":false,\"err\":\"load\"}")
    exit(0)
}

let ciImg = CIImage(cgImage: cgImg)
let W = CGFloat(cgImg.width)
let H = CGFloat(cgImg.height)
let ctx = CIContext(options: [.useSoftwareRenderer: false])

func polishPaper(_ img: CIImage, whiteBalance: Bool) -> CIImage {
    var out = img
    if whiteBalance, let cg = ctx.createCGImage(out, from: out.extent) {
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
                samples.append((0.299 * r + 0.587 * g + 0.114 * b, r, g, b))
            }
            samples.sort { $0.0 < $1.0 }
            let lo = Int(Double(samples.count) * 0.78)
            let hi = Int(Double(samples.count) * 0.94)
            var sr = 0.0, sg = 0.0, sb = 0.0
            for j in lo..<hi { sr += samples[j].1; sg += samples[j].2; sb += samples[j].3 }
            let n = Double(max(1, hi - lo))
            let pr = sr / n, pg = sg / n, pb = sb / n
            // Only apply white-balance shift if the paper looks light (lum > 0.45) so dark covers don't get blown out!
            let lum = 0.299 * pr + 0.587 * pg + 0.114 * pb
            if lum > 0.48 {
                let targetR = 0.95, targetG = 0.945, targetB = 0.935
                let kr = min(1.45, max(0.85, targetR / max(0.25, pr)))
                let kg = min(1.45, max(0.85, targetG / max(0.25, pg)))
                let kb = min(1.45, max(0.85, targetB / max(0.25, pb)))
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
    out = out.applyingFilter("CIColorControls", parameters: ["inputContrast": 1.03])
    out = out.applyingFilter("CISharpenLuminance", parameters: ["inputSharpness": 0.38])
    return out
}

func saveJPEG(_ image: CIImage, to path: String) -> (Int, Int) {
    let img = image.transformed(by: CGAffineTransform(translationX: -image.extent.origin.x, y: -image.extent.origin.y))
    guard let outCG = ctx.createCGImage(img, from: img.extent) else { return (0, 0) }
    let url = URL(fileURLWithPath: path) as CFURL
    guard let dest = CGImageDestinationCreateWithURL(url, UTType.jpeg.identifier as CFString, 1, nil) else { return (0, 0) }
    CGImageDestinationAddImage(dest, outCG, [kCGImageDestinationLossyCompressionQuality: 0.93] as CFDictionary)
    CGImageDestinationFinalize(dest)
    return (outCG.width, outCG.height)
}

func pt(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * W, y: p.y * H) }
func inset(_ a: CGPoint, toward b: CGPoint, by t: CGFloat) -> CGPoint {
    CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
}

let req = VNDetectRectanglesRequest()
req.maximumObservations = 8
if mode == "spine" {
    req.minimumConfidence = 0.25
    req.minimumAspectRatio = 0.04
    req.maximumAspectRatio = 0.28
    req.minimumSize = 0.22
} else {
    req.minimumConfidence = 0.35
    req.minimumAspectRatio = 0.45
    req.maximumAspectRatio = 0.92
    req.minimumSize = 0.28
}

let handler = VNImageRequestHandler(cgImage: cgImg, options: [:])
try? handler.perform([req])

if let obs = req.results?.first {
    let tl0 = pt(obs.topLeft), tr0 = pt(obs.topRight), bl0 = pt(obs.bottomLeft), br0 = pt(obs.bottomRight)
    let ix: CGFloat = mode == "spine" ? 0.04 : 0.015
    let iy: CGFloat = 0.012
    let tl = inset(inset(tl0, toward: tr0, by: ix), toward: bl0, by: iy)
    let tr = inset(inset(tr0, toward: tl0, by: ix), toward: br0, by: iy)
    let bl = inset(inset(bl0, toward: br0, by: ix), toward: tl0, by: iy)
    let br = inset(inset(br0, toward: bl0, by: ix), toward: tr0, by: iy)

    let f = CIFilter(name: "CIPerspectiveCorrection")!
    f.setValue(ciImg, forKey: kCIInputImageKey)
    f.setValue(CIVector(cgPoint: tl), forKey: "inputTopLeft")
    f.setValue(CIVector(cgPoint: tr), forKey: "inputTopRight")
    f.setValue(CIVector(cgPoint: bl), forKey: "inputBottomLeft")
    f.setValue(CIVector(cgPoint: br), forKey: "inputBottomRight")
    if let warped = f.outputImage {
        let (ow, oh) = saveJPEG(polishPaper(warped, whiteBalance: wb), to: outPath)
        let asp = oh > 0 ? Double(ow) / Double(oh) : 0
        print(String(format: "{\"ok\":true,\"w\":%d,\"h\":%d,\"aspect\":%.3f,\"conf\":%.2f}", ow, oh, asp, obs.confidence))
        exit(0)
    }
}
print("{\"ok\":false,\"err\":\"no_rect\"}")
