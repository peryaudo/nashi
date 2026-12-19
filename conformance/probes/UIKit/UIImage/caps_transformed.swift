// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_caps_transformed(_ r: Recorder) {
    func bitmap() -> CGImage {
        let w = 224, h = 192
        // Three bands on each stored axis. At scale 2 their boundaries
        // are the four distinct requested point insets.
        var bytes: [UInt8] = []
        for y in 0..<h {
            let row = y < 32 ? 0 : (y < 128 ? 1 : 2)
            for x in 0..<w {
                let column = x < 48 ? 0 : (x < 144 ? 1 : 2)
                let i = row*3+column
                bytes += [UInt8(17+i*23), UInt8(220-i*19), UInt8(31+i*11), 255]
            }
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
    let image = UIImage(cgImage: bitmap(),scale: 2,orientation: .right)
    let cap = UIEdgeInsets(top: 16,left: 24,bottom: 32,right: 40)
    let copy = image.resizableImage(withCapInsets: cap, resizingMode: .stretch)
    let drawn = canvas(256,272) { _ in
        copy.draw(in: CGRect(x: 0,y: 0,width: 256,height: 272))
    }
    // The stored bands turn into x=64,160 and y=48,144 in displayed pixels.
    // Under the four readings (displayed points, stored points, displayed
    // pixels, stored pixels), the stretched x boundaries are approximately
    // (72,240), (32,240), (82,240), (68,222); the y boundaries are
    // (44,212), (24,232), (53,188), (48,192). Sample between those
    // candidates, at least five destination pixels from each boundary.
    r.record("row", row(copy))
    r.record("horizontal", pixels(drawn, [(16,120),(49,120),(77,120),(152,120),(231,120),(248,120)]), as: .sample)
    r.record("vertical", pixels(drawn, [(152,12),(152,34),(152,120),(152,202),(152,222),(152,252)]), as: .sample)
}
