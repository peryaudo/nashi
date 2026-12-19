// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_stroke_line_settings(_ r: Recorder) {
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
        c.cgContext.setLineWidth(4)
        c.stroke(CGRect(x: 10, y: 10, width: 20, height: 12))
        c.cgContext.stroke(CGRect(x: 10, y: 25, width: 20, height: 3))
    }
    // At y = 16, sweep from outside the left edge through the interior.
    r.record("width", pixels(im, [(120,256),(132,256),(140,256),(148,256),
                                  (156,256),(164,256),(172,256),(184,256),
                                  (200,256),(216,256),(232,256),(248,256)]), as: .sample)
    r.record("laterWidth", pixels(im, [(320,380),(320,392),(320,408),(320,424),(320,440)]), as: .sample)
}
