// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

@MainActor
func probe_UIKit_UIImage_decode_png_p(_ r: Recorder) {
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
        137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,40,0,0,0,24,
        8,3,0,0,0,191,90,79,242,0,0,2,166,80,76,84,69,0,0,0,0,0,0,0,
        0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
        0,0,51,0,0,102,0,0,153,0,0,204,0,0,255,0,0,0,51,0,51,51,0,102,
        51,0,153,51,0,204,51,0,255,51,0,0,102,0,51,102,0,102,102,0,153,102,0,204,
        102,0,255,102,0,0,153,0,51,153,0,102,153,0,153,153,0,204,153,0,255,153,0,0,
        204,0,51,204,0,102,204,0,153,204,0,204,204,0,255,204,0,0,255,0,51,255,0,102,
        255,0,153,255,0,204,255,0,255,255,0,0,0,51,51,0,51,102,0,51,153,0,51,204,
        0,51,255,0,51,0,51,51,51,51,51,102,51,51,153,51,51,204,51,51,255,51,51,0,
        102,51,51,102,51,102,102,51,153,102,51,204,102,51,255,102,51,0,153,51,51,153,51,102,
        153,51,153,153,51,204,153,51,255,153,51,0,204,51,51,204,51,102,204,51,153,204,51,204,
        204,51,255,204,51,0,255,51,51,255,51,102,255,51,153,255,51,204,255,51,255,255,51,0,
        0,102,51,0,102,102,0,102,153,0,102,204,0,102,255,0,102,0,51,102,51,51,102,102,
        51,102,153,51,102,204,51,102,255,51,102,0,102,102,51,102,102,102,102,102,153,102,102,204,
        102,102,255,102,102,0,153,102,51,153,102,102,153,102,153,153,102,204,153,102,255,153,102,0,
        204,102,51,204,102,102,204,102,153,204,102,204,204,102,255,204,102,0,255,102,51,255,102,102,
        255,102,153,255,102,204,255,102,255,255,102,0,0,153,51,0,153,102,0,153,153,0,153,204,
        0,153,255,0,153,0,51,153,51,51,153,102,51,153,153,51,153,204,51,153,255,51,153,0,
        102,153,51,102,153,102,102,153,153,102,153,204,102,153,255,102,153,0,153,153,51,153,153,102,
        153,153,153,153,153,204,153,153,255,153,153,0,204,153,51,204,153,102,204,153,153,204,153,204,
        204,153,255,204,153,0,255,153,51,255,153,102,255,153,153,255,153,204,255,153,255,255,153,0,
        0,204,51,0,204,102,0,204,153,0,204,204,0,204,255,0,204,0,51,204,51,51,204,102,
        51,204,153,51,204,204,51,204,255,51,204,0,102,204,51,102,204,102,102,204,153,102,204,204,
        102,204,255,102,204,0,153,204,51,153,204,102,153,204,153,153,204,204,153,204,255,153,204,0,
        204,204,51,204,204,102,204,204,153,204,204,204,204,204,255,204,204,0,255,204,51,255,204,102,
        255,204,153,255,204,204,255,204,255,255,204,0,0,255,51,0,255,102,0,255,153,0,255,204,
        0,255,255,0,255,0,51,255,51,51,255,102,51,255,153,51,255,204,51,255,255,51,255,0,
        102,255,51,102,255,102,102,255,153,102,255,204,102,255,255,102,255,0,153,255,51,153,255,102,
        153,255,153,153,255,204,153,255,255,153,255,0,204,255,51,204,255,102,204,255,153,204,255,204,
        204,255,255,204,255,0,255,255,51,255,255,102,255,255,153,255,255,204,255,255,255,255,255,117,
        131,221,68,0,0,1,128,73,68,65,84,120,156,101,81,59,150,195,32,12,228,16,78,97,
        237,65,150,20,246,38,141,185,136,105,204,165,80,99,46,18,154,248,82,171,145,240,103,55,
        79,60,33,63,134,249,96,215,249,238,99,165,249,179,28,142,8,167,4,204,168,200,244,72,
        207,229,249,167,207,206,11,202,11,64,122,155,198,46,197,37,38,89,179,14,232,207,69,24,
        239,29,221,165,147,12,221,15,62,125,152,131,28,161,100,210,57,46,238,83,216,119,234,74,
        200,180,148,117,138,14,154,215,194,181,20,39,168,137,179,16,197,163,176,34,140,239,190,46,
        235,230,69,30,198,2,204,65,19,151,98,16,32,93,95,166,165,22,216,50,167,169,161,82,
        243,168,153,169,37,215,14,143,97,111,141,85,164,111,199,162,214,67,147,107,176,128,100,42,
        125,172,67,58,157,208,9,121,30,201,253,11,221,164,1,9,179,253,19,123,42,199,69,107,
        187,246,158,6,234,71,89,82,100,53,56,57,172,165,202,185,118,174,242,197,3,141,6,26,
        80,54,59,206,91,230,55,215,92,94,44,251,186,229,202,74,116,32,109,114,165,50,86,222,
        24,194,149,119,233,129,204,64,79,122,139,28,175,181,100,0,54,112,150,87,169,43,27,143,
        162,119,198,209,193,83,5,154,65,157,97,179,152,183,29,107,163,43,89,40,54,80,101,164,
        169,16,48,61,19,110,248,30,169,69,85,121,11,82,97,63,2,31,224,129,144,154,149,79,
        208,26,232,205,124,66,250,246,78,144,54,131,205,97,205,224,223,35,123,193,248,222,118,77,
        205,154,21,175,83,16,190,42,17,125,159,137,240,142,176,134,31,35,49,248,165,207,89,215,
        241,72,97,65,112,237,23,146,125,66,99,233,158,52,18,0,0,0,0,73,69,78,68,174,
        66,96,130
    ])
    guard let image = UIImage(data: bytes) else { r.record("decoded", false); return }
    r.record("attributes", row(image))
    r.record("format", format(image))
    r.record("samples", quadrants(image), as: .sample)
    let source = CGImageSourceCreateWithData(bytes as CFData, nil)!
    if let cg = CGImageSourceCreateImageAtIndex(source, 0, nil) { r.record("sourceFormat", format(UIImage(cgImage: cg))) }
}
