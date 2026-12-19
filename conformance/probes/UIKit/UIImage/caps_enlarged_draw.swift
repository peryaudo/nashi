// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_caps_enlarged_draw(_ r: Recorder) {
    func cells(_ count: Int) -> CGImage {
        let w = count * 8
        var bytes: [UInt8] = []
        for y in 0..<w {
            for x in 0..<w {
                let i = (y / 8) * count + x / 8
                bytes += [UInt8(17 + i * 11), UInt8(220 - i * 9), UInt8(30 + i * 13), 255]
            }
        }
        return CGImage(width: w, height: w, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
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
    let image = UIImage(cgImage: cells(3))
    let inset = UIEdgeInsets(top: 8,left: 8,bottom: 8,right: 8)
    let rect = CGRect(x: 0,y: 0,width: 72,height: 56)
    // (12,12) is in the extended center with caps, and in the top-left cell
    // if the entire image is stretched. Other samples distinguish the edges.
    let points = [(4,4),(12,12),(36,4),(4,28),(36,28),(68,28),(60,44),(68,52)]
    let plain = canvas(72,56) { _ in image.draw(in: rect) }
    r.record("plain", pixels(plain, points), as: .sample)
    for mode: UIImage.ResizingMode in [.tile,.stretch] {
        let copy = image.resizableImage(withCapInsets: inset, resizingMode: mode)
        let short = canvas(72,56) { _ in copy.draw(in: rect) }
        let long = canvas(72,56) { _ in copy.draw(in: rect, blendMode: .normal, alpha: 1) }
        r.record("short_\(mode.rawValue)", pixels(short, points), as: .sample)
        r.record("long_\(mode.rawValue)", pixels(long, points), as: .sample)
    }
}
