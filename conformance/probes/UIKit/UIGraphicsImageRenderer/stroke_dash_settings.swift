// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_stroke_dash_settings(_ r: Recorder) {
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
    f.scale = 16
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let im = renderer.image { c in
        c.cgContext.setStrokeColor(red: 1, green: 0, blue: 0, alpha: 1)
        c.cgContext.setLineDash(phase: 0, lengths: [4, 4])
        c.stroke(CGRect(x: 10, y: 10, width: 20, height: 12))
    }
    // Sweep the top border at a quarter and three quarters of a point inside
    // and a quarter point outside, over two full dash periods.
    // Columns are offset by one point from the nearest dash end.
    let points = [156, 164, 172].flatMap { y in
        [200, 232, 264, 296, 328, 360, 392, 424, 456].map { x in (x, y) }
    }
    r.record("dash", pixels(im, points), as: .sample)
}
