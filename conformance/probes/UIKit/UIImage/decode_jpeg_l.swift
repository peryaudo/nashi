// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

@MainActor
func probe_UIKit_UIImage_decode_jpeg_l(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        func number(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : String(describing: x) }
        func insets(_ i: UIEdgeInsets) -> [Any] { [i.top,i.left,i.bottom,i.right].map(number) }
        return ["size": [number(image.size.width), number(image.size.height)], "scale": number(image.scale),
                "orientation": image.imageOrientation.rawValue, "mode": image.renderingMode.rawValue,
                "cap": insets(image.capInsets), "resize": image.resizingMode.rawValue,
                "alignment": insets(image.alignmentRectInsets), "rtl": image.flipsForRightToLeftLayoutDirection,
                "pixels": image.cgImage.map { [$0.width,$0.height] } ?? []]
    }
    func canvas(_ w: CGFloat, _ h: CGFloat, _ scale: CGFloat = 1, _ draw: (CGContext) -> Void) -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = scale
        f.opaque = false
        f.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: f).image { draw($0.cgContext) }
    }
    func pixels(_ image: UIImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let cg = image.cgImage,
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y*c.bytesPerRow+x*4+$0])/255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    func quadrants(_ image: UIImage) -> [[Double]] {
        let w = Int(image.size.width * image.scale), h = Int(image.size.height * image.scale)
        guard w >= 8, h >= 8, w <= 128, h <= 128 else { return [] }
        let drawn = canvas(CGFloat(w+8), CGFloat(h+8)) { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        return pixels(drawn, [(w/4,h/4),(3*w/4,h/4),(w/4,3*h/4),(3*w/4,3*h/4),(w+4,h/2),(w/2,h+4)])
    }
    func format(_ image: UIImage) -> [String: Any] {
        guard let cg = image.cgImage else { return [:] }
        return ["bits": cg.bitsPerComponent, "pixelBits": cg.bitsPerPixel, "alpha": cg.alphaInfo.rawValue,
                "bitmap": cg.bitmapInfo.rawValue, "space": (cg.colorSpace?.name).map { $0 as String } ?? "",
                "model": cg.colorSpace?.model.rawValue ?? -1]
    }
    // Pillow 10.2: 40x24, four RGB quadrants (210,60,20), (30,180,90), (40,70,220), (180,100,20).
    let bytes = Data([
        255,216,255,224,0,16,74,70,73,70,0,1,1,0,0,1,0,1,0,0,255,219,0,67,
        0,2,1,1,1,1,1,2,1,1,1,2,2,2,2,2,4,3,2,2,2,2,5,4,
        4,3,4,6,5,6,6,6,5,6,6,6,7,9,8,6,7,9,7,6,6,8,11,8,
        9,10,10,10,10,10,6,8,11,12,11,10,12,9,10,10,10,255,192,0,11,8,0,24,
        0,40,1,1,17,0,255,196,0,31,0,0,1,5,1,1,1,1,1,1,0,0,0,0,
        0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,255,196,0,181,16,0,2,1,3,
        3,2,4,3,5,5,4,4,0,0,1,125,1,2,3,0,4,17,5,18,33,49,65,6,
        19,81,97,7,34,113,20,50,129,145,161,8,35,66,177,193,21,82,209,240,36,51,98,114,
        130,9,10,22,23,24,25,26,37,38,39,40,41,42,52,53,54,55,56,57,58,67,68,69,
        70,71,72,73,74,83,84,85,86,87,88,89,90,99,100,101,102,103,104,105,106,115,116,117,
        118,119,120,121,122,131,132,133,134,135,136,137,138,146,147,148,149,150,151,152,153,154,162,163,
        164,165,166,167,168,169,170,178,179,180,181,182,183,184,185,186,194,195,196,197,198,199,200,201,
        202,210,211,212,213,214,215,216,217,218,225,226,227,228,229,230,231,232,233,234,241,242,243,244,
        245,246,247,248,249,250,255,218,0,8,1,1,0,0,63,0,240,250,43,178,248,73,255,0,
        49,15,251,101,255,0,179,215,101,69,124,223,255,0,11,67,254,160,127,249,51,255,0,216,
        209,255,0,11,67,254,160,127,249,51,255,0,216,215,125,240,63,199,95,218,159,218,159,241,
        43,217,179,200,255,0,150,249,206,124,207,246,125,171,190,255,0,132,147,254,156,191,242,39,
        255,0,90,143,248,73,63,233,203,255,0,34,127,245,171,229,122,43,210,191,103,159,249,140,
        127,219,191,254,212,175,74,162,191,255,217
    ])
    guard let image = UIImage(data: bytes) else { r.record("decoded", false); return }
    r.record("attributes", row(image))
    r.record("format", format(image))
    r.record("samples", quadrants(image), as: .sample)
    let source = CGImageSourceCreateWithData(bytes as CFData, nil)!
    if let cg = CGImageSourceCreateImageAtIndex(source, 0, nil) { r.record("sourceFormat", format(UIImage(cgImage: cg))) }
}
