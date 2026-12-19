// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

@MainActor
func probe_UIKit_UIImage_decode_png_l(_ r: Recorder) {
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
        8,0,0,0,0,173,239,224,28,0,0,0,38,73,68,65,84,120,156,99,76,97,192,4,
        146,88,196,152,176,136,97,5,163,10,7,171,66,150,87,88,4,249,233,98,245,168,66,58,
        43,4,0,30,154,1,168,50,103,211,78,0,0,0,0,73,69,78,68,174,66,96,130
    ])
    guard let image = UIImage(data: bytes) else { r.record("decoded", false); return }
    r.record("attributes", row(image))
    r.record("format", format(image))
    r.record("samples", quadrants(image), as: .sample)
    let source = CGImageSourceCreateWithData(bytes as CFData, nil)!
    if let cg = CGImageSourceCreateImageAtIndex(source, 0, nil) { r.record("sourceFormat", format(UIImage(cgImage: cg))) }
}
