// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_caps_scaled_axes(_ r: Recorder) {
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
    let cg = bitmap()
    // Candidate boundary intervals are calculated from the stored bands,
    // using unrotated or turned point/pixel caps and ordinary whole-image stretch.
    // Sample the interiors of the resulting intervals along both central axes.
    let cases: [(UIImage.Orientation, CGFloat, [Int], [Int])] = [
        (.up,1,[24,109,170,216],[16,38,113,194,240]),
        (.up,2,[12,34,109,172,198,236],[8,25,113,191,220,256]),
        (.right,1,[32,72,149,218,240],[24,116,180,232]),
        (.right,2,[8,16,49,77,120,149,192,231,248],[8,12,34,80,116,160,181,202,222,252,260]),
        (.left,1,[16,37,106,181,224],[40,88,155,218,248]),
        (.left,2,[8,21,106,179,209,240],[20,60,88,156,218,240,260])
    ]
    for (orientation,scale,xs,ys) in cases {
        let image = UIImage(cgImage: cg, scale: scale, orientation: orientation)
        let cap = UIEdgeInsets(top: 32/scale,left: 48/scale,bottom: 64/scale,right: 80/scale)
        let copy = image.resizableImage(withCapInsets: cap, resizingMode: .stretch)
        let drawn = canvas(256,272) { _ in copy.draw(in: CGRect(x: 0,y: 0,width: 256,height: 272)) }
        let key = "\(orientation.rawValue)_\(scale)"
        // Central-axis reference positions fall within the central source bands.
        r.record("row_"+key, row(copy))
        r.record("horizontal_"+key, pixels(drawn, xs.map { ($0,136) }), as: .sample)
        r.record("vertical_"+key, pixels(drawn, ys.map { (128,$0) }), as: .sample)
    }
}
