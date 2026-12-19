// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_retained_cgContext(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

    func pixels(_ im: UIImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let cg = im.cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let c = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = c.data else { return [] }
        c.interpolationQuality = .none
        c.setBlendMode(.copy)
        c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let result = points.map { x, y in
            (0..<4).map { Double(bytes[y * c.bytesPerRow + x * 4 + $0]) / 255 }
        }
        withExtendedLifetime(c) {}
        return result
    }
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    var kept: UIGraphicsImageRendererContext?
    let im = renderer.image { c in kept = c }
    r.record("before", pixels(im, [(16,16),(50,40)]), as: .sample)
    kept!.cgContext.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    kept!.cgContext.fill(CGRect(x: 3, y: 4, width: 12, height: 8))
    r.record("image", sizeValues(im.size))
    r.record("after", pixels(im, [(16,16),(50,40)]), as: .sample)
}
