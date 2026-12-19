// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_caps_partial_tiles(_ r: Recorder) {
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
    let image = UIImage(cgImage: cells(4))
    let inset = UIEdgeInsets(top: 8,left: 8,bottom: 8,right: 8)
    for mode: UIImage.ResizingMode in [.tile,.stretch] {
     let copy = image.resizableImage(withCapInsets: inset, resizingMode: mode)
     let drawn = canvas(56,56) { _ in copy.draw(in: CGRect(x: 0,y: 0,width: 56,height: 56)) }
     // Tile cells are eight pixels wide. Stretch maps the two interior
     // cells onto 8..<28 and 28..<48, so use their interiors separately.
     let points = mode == .tile
         ? [(4,4),(12,12),(20,20),(28,28),(36,36),(44,44),(52,52)]
         : [(4,4),(14,14),(20,20),(20,36),(36,20),(36,36),(42,42),(52,52)]
     r.record("samples_\(mode.rawValue)", pixels(drawn, points), as: .sample)
    }
}
