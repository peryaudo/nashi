// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_drawing_context_at_long(_ r: Recorder) {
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
    let image = UIImage(cgImage: bitmap())
    let rect = CGRect(x: 0,y: 0,width: 40,height: 24)
    let drawn = canvas(60,40) { c in
     c.setFillColor(red: 0.2,green: 0.5,blue: 0.8,alpha: 1)
     c.fill(CGRect(x: 0,y: 0,width: 60,height: 40))
     c.setAlpha(0.5)
     c.setBlendMode(.multiply)
     c.interpolationQuality = .none
     let before = c.ctm
     let clip = c.boundingBoxOfClipPath
     image.draw(at: .zero, blendMode: .normal, alpha: 0.5)
     r.record("ctm", before == c.ctm)
     r.record("clip", clip == c.boundingBoxOfClipPath)
     r.record("interpolation", c.interpolationQuality.rawValue)
     c.fill(CGRect(x: 44,y: 0,width: 16,height: 24))
    }
    r.record("samples", pixels(drawn, [(10,6),(30,18),(52,12)]), as: .sample)
}
