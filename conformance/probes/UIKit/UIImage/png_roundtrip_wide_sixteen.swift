// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_png_roundtrip_wide_sixteen(_ r: Recorder) {
    func row(_ image: UIImage) -> [String: Any] {
        func number(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : String(describing: x) }
        func insets(_ i: UIEdgeInsets) -> [Any] { [i.top,i.left,i.bottom,i.right].map(number) }
        return ["size": [number(image.size.width), number(image.size.height)], "scale": number(image.scale),
                "orientation": image.imageOrientation.rawValue, "mode": image.renderingMode.rawValue,
                "cap": insets(image.capInsets), "resize": image.resizingMode.rawValue,
                "alignment": insets(image.alignmentRectInsets), "rtl": image.flipsForRightToLeftLayoutDirection,
                "pixels": image.cgImage.map { [$0.width,$0.height] } ?? []]
    }
    func pixels(_ cg: CGImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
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
    // Repeated bytes for 16-bit components make the source independent of byte order.
    let colors: [[UInt8]] = [[210,210,60,60,20,20,255,255],[30,30,180,180,90,90,255,255],[40,40,70,70,220,220,255,255],[90,90,50,50,10,10,128,128]]
    var bytes: [UInt8] = []
    for y in 0..<24 {
        for x in 0..<40 {
            bytes += colors[(y < 12 ? 0 : 2)+(x < 20 ? 0 : 1)]
        }
    }
    let provider = CGDataProvider(data: Data(bytes) as CFData)!
    guard let cg = CGImage(width: 40,height: 24,bitsPerComponent: 16,bitsPerPixel: 64,bytesPerRow: 40*64/8,
                           space: CGColorSpace(name: CGColorSpace.displayP3)!,bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                           provider: provider,decode: nil,shouldInterpolate: false,intent: .defaultIntent) else {
        r.record("created", false)
        return
    }
    let original = UIImage(cgImage: cg,scale: 2,orientation: .up)
    let points = [(10,6),(30,6),(10,18),(30,18)]
    r.record("source", row(original))
    r.record("sourcePixels", pixels(cg, points), as: .sample)
    guard let encoded = original.pngData(), let decoded = UIImage(data: encoded) else {
        r.record("decoded", false)
        return
    }
    r.record("decoded", row(decoded))
    if let backing = decoded.cgImage {
        r.record("decodedBits", [backing.bitsPerComponent,backing.bitsPerPixel])
        let w = backing.width, h = backing.height
        if w >= 16, h >= 16 {
            r.record("decodedPixels", pixels(backing, [(w/4,h/4),(3*w/4,h/4),(w/4,3*h/4),(3*w/4,3*h/4)]), as: .sample)
        }
    }
}
