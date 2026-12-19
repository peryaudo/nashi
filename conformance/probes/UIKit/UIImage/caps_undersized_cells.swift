// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_caps_undersized_cells(_ r: Recorder) {
    func cells(_ count: Int) -> CGImage {
        let w = count * 64
        var bytes: [UInt8] = []
        for y in 0..<w {
            for x in 0..<w {
                let i = (y / 64) * count + x / 64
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
    let inset = UIEdgeInsets(top: 64,left: 64,bottom: 64,right: 64)
    // For width 96, the candidate seams are x=32,48,64.
    // For height 80 they are y=16,40,64. All samples are inside
    // the rectangle, at least eight pixels away from those seams.
    let points = [(12,8),(40,8),(56,8),(84,8),
                  (12,28),(40,28),(56,28),(84,28),
                  (12,52),(40,52),(56,52),(84,52),
                  (12,72),(40,72),(56,72),(84,72)]
    for mode: UIImage.ResizingMode in [.tile,.stretch] {
        let copy = image.resizableImage(withCapInsets: inset, resizingMode: mode)
        let drawn = canvas(96,80) { _ in copy.draw(in: CGRect(x: 0,y: 0,width: 96,height: 80)) }
        r.record("samples_\(mode.rawValue)", pixels(drawn, points), as: .sample)
    }
}
