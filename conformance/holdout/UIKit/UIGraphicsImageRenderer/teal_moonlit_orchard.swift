// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_teal_moonlit_orchard(_ r: Recorder) {
    func pixels(_ im: UIImage, _ points: [(Int, Int)]) -> [[Double]] {
        guard let cg = im.cgImage,
              let space = CGColorSpace(name: CGColorSpace.displayP3),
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

    for range in [UIGraphicsImageRendererFormat.Range.unspecified, .automatic, .extended, .standard] {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 2
        f.preferredRange = range
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 16), format: f)
        let im = renderer.image { c in
            let p3 = CGColorSpace(name: CGColorSpace.displayP3)!
            let ext = CGColorSpace(name: CGColorSpace.extendedSRGB)!
            c.cgContext.setFillColor(CGColor(colorSpace: p3, components: [1, 0, 0, 1])!)
            c.fill(CGRect(x: 2, y: 2, width: 8, height: 10))
            c.cgContext.setFillColor(CGColor(colorSpace: ext, components: [1.1, -0.1, 0.6, 1])!)
            c.fill(CGRect(x: 14, y: 2, width: 8, height: 10))
        }
        r.record(String(range.rawValue), pixels(im, [(12,12),(36,12)]), as: .sample)
    }
}
