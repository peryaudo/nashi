// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

@MainActor
func probe_UIKit_UIImage_decode_jpeg_rgb(_ r: Recorder) {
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
        9,10,10,10,10,10,6,8,11,12,11,10,12,9,10,10,10,255,219,0,67,1,2,2,
        2,2,2,2,5,3,3,5,10,7,6,7,10,10,10,10,10,10,10,10,10,10,10,10,
        10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,
        10,10,10,10,10,10,10,10,10,10,10,10,10,10,255,192,0,17,8,0,24,0,40,3,
        1,17,0,2,17,1,3,17,1,255,196,0,31,0,0,1,5,1,1,1,1,1,1,0,
        0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,255,196,0,181,16,0,
        2,1,3,3,2,4,3,5,5,4,4,0,0,1,125,1,2,3,0,4,17,5,18,33,
        49,65,6,19,81,97,7,34,113,20,50,129,145,161,8,35,66,177,193,21,82,209,240,36,
        51,98,114,130,9,10,22,23,24,25,26,37,38,39,40,41,42,52,53,54,55,56,57,58,
        67,68,69,70,71,72,73,74,83,84,85,86,87,88,89,90,99,100,101,102,103,104,105,106,
        115,116,117,118,119,120,121,122,131,132,133,134,135,136,137,138,146,147,148,149,150,151,152,153,
        154,162,163,164,165,166,167,168,169,170,178,179,180,181,182,183,184,185,186,194,195,196,197,198,
        199,200,201,202,210,211,212,213,214,215,216,217,218,225,226,227,228,229,230,231,232,233,234,241,
        242,243,244,245,246,247,248,249,250,255,196,0,31,1,0,3,1,1,1,1,1,1,1,1,
        1,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,255,196,0,181,17,0,
        2,1,2,4,4,3,4,7,5,4,4,0,1,2,119,0,1,2,3,17,4,5,33,49,
        6,18,65,81,7,97,113,19,34,50,129,8,20,66,145,161,177,193,9,35,51,82,240,21,
        98,114,209,10,22,36,52,225,37,241,23,24,25,26,38,39,40,41,42,53,54,55,56,57,
        58,67,68,69,70,71,72,73,74,83,84,85,86,87,88,89,90,99,100,101,102,103,104,105,
        106,115,116,117,118,119,120,121,122,130,131,132,133,134,135,136,137,138,146,147,148,149,150,151,
        152,153,154,162,163,164,165,166,167,168,169,170,178,179,180,181,182,183,184,185,186,194,195,196,
        197,198,199,200,201,202,210,211,212,213,214,215,216,217,218,226,227,228,229,230,231,232,233,234,
        242,243,244,245,246,247,248,249,250,255,218,0,12,3,1,0,2,17,3,17,0,63,0,240,
        250,254,75,63,211,128,160,14,203,225,39,252,196,63,237,151,254,207,95,101,194,95,242,251,
        254,221,255,0,219,143,243,111,246,132,255,0,205,53,255,0,115,159,251,168,118,85,246,71,
        249,182,20,1,243,127,252,45,15,250,129,255,0,228,207,255,0,99,95,210,223,241,35,159,
        245,80,127,229,167,255,0,124,159,235,183,252,77,247,253,73,63,242,231,255,0,189,195,254,
        22,135,253,64,255,0,242,103,255,0,177,163,254,36,115,254,170,15,252,180,255,0,239,144,
        255,0,137,190,255,0,169,39,254,92,255,0,247,185,223,124,15,241,215,246,167,246,167,252,
        74,246,108,242,63,229,190,115,159,51,253,159,106,252,79,198,47,11,63,226,95,126,163,254,
        217,245,223,174,251,95,249,119,236,121,61,143,179,254,253,94,110,111,107,253,219,114,245,190,
        159,155,248,131,134,255,0,137,181,250,182,191,217,191,217,188,255,0,245,17,237,62,177,201,
        255,0,94,57,57,61,135,247,249,185,254,207,46,189,247,252,36,159,244,229,255,0,145,63,
        250,213,248,159,250,249,255,0,80,255,0,249,63,255,0,106,126,111,255,0,18,95,255,0,
        83,223,252,181,255,0,239,128,255,0,132,147,254,156,191,242,39,255,0,90,143,245,243,254,
        161,255,0,242,127,254,212,63,226,75,255,0,234,123,255,0,150,191,253,240,124,175,95,238,
        145,249,232,80,7,165,126,207,63,243,24,255,0,183,127,253,169,95,231,175,211,199,254,105,
        223,251,155,255,0,221,83,250,83,232,243,255,0,51,63,251,131,255,0,185,79,74,175,243,
        212,254,148,10,0,255,217
    ])
    guard let image = UIImage(data: bytes) else { r.record("decoded", false); return }
    r.record("attributes", row(image))
    r.record("format", format(image))
    r.record("samples", quadrants(image), as: .sample)
    let source = CGImageSourceCreateWithData(bytes as CFData, nil)!
    if let cg = CGImageSourceCreateImageAtIndex(source, 0, nil) { r.record("sourceFormat", format(UIImage(cgImage: cg))) }
}
