// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_stroke_join_settings(_ r: Recorder) {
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

    // Probe both join settings using the same geometry. Corner samples include
    // positions covered by a miter but outside the radius of a round join,
    // for centered and inset strokes with width 4.
    let points = [(132,132),(148,148),(164,164),(172,172),
                  (196,164),(164,196),(196,196),(164,256),(184,256)]
    for join in [CGLineJoin.miter, .round] {
        let im = renderer.image { c in
            c.cgContext.setStrokeColor(red: 1, green: 0, blue: 0, alpha: 1)
            c.cgContext.setLineWidth(4)
            c.cgContext.setLineJoin(join)
            c.stroke(CGRect(x: 10, y: 10, width: 20, height: 12))
        }
        r.record(String(join.rawValue), pixels(im, points), as: .sample)
    }
}
