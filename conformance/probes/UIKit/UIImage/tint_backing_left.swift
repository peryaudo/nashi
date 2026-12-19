// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_tint_backing_left(_ r: Recorder) {
    func bitmap(_ w: Int = 40, _ h: Int = 24, _ translucent: Bool = false) -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255],
                                 translucent ? [90, 50, 10, 128] : [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<h {
            for x in 0..<w { bytes += colors[(y < h/2 ? 0 : 2) + (x < w/2 ? 0 : 1)] }
        }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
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
    let cg = bitmap(40,24,true)
    let original = UIImage(cgImage: cg, scale: 2, orientation: .left)
        .resizableImage(withCapInsets: UIEdgeInsets(top: 2,left: 3,bottom: 4,right: 5), resizingMode: .stretch)
        .withAlignmentRectInsets(UIEdgeInsets(top: 1,left: 2,bottom: 3,right: 4))
        .withRenderingMode(.alwaysTemplate)
    let tinted = original.withTintColor(UIColor(red: 0.1,green: 0.8,blue: 0.4,alpha: 0.5))
    r.record("original", row(original))
    r.record("tinted", row(tinted))
    r.record("sameInput", tinted.cgImage === cg)
    r.record("sameBacking", tinted.cgImage === original.cgImage)
    let points = [(10,6),(30,6),(10,18),(30,18)]
    if let backing = original.cgImage {
        r.record("originalPixels", pixels(backing, points), as: .sample)
    }
    if let backing = tinted.cgImage {
        let w = backing.width, h = backing.height
        if w >= 16, h >= 16 {
            r.record("tintedPixels", pixels(backing, [(w/4,h/4),(3*w/4,h/4),(w/4,3*h/4),(3*w/4,3*h/4)]), as: .sample)
        }
    }
}
