// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_caps_narrow_centers(_ r: Recorder) {
    func bitmap(_ cap: Int, _ center: Int) -> CGImage {
        let w = cap*2+center, h = 24
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255]]
        var bytes = [UInt8]()
        for _ in 0..<h {
            for x in 0..<w { bytes += colors[x < cap ? 0 : (x < cap+center ? 1 : 2)] }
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
    for scale in [2,3] {
        for center in [1,3] {
            let capPixels = 16*scale
            let image = UIImage(cgImage: bitmap(capPixels,center), scale: CGFloat(scale), orientation: .up)
            let cap = UIEdgeInsets(top: 0,left: 16,bottom: 0,right: 16)
            let copy = image.resizableImage(withCapInsets: cap, resizingMode: .tile)
            let drawn = canvas(96,48,2) { _ in copy.draw(in: CGRect(x: 0,y: 0,width: 96,height: 48)) }
            let key = "\(scale)_\(center)"
            r.record("row_"+key, row(copy))
            // In this 192-pixel output the nominal cap boundaries are x=32
            // and x=160. Wider caps also leave room beyond a displaced
            // color transition. The previous 8-point caps at scale 3
            // changed color near the middle of the nominal right cap.
            // Sample the outermost quarter of the widened right cap.
            r.record("samples_"+key, pixels(drawn, [(12,24),(52,24),(96,24),(140,24),(185,24)]), as: .sample)
        }
    }
}
