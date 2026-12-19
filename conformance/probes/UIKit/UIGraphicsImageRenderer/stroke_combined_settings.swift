// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_stroke_combined_settings(_ r: Recorder) {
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
        c.cgContext.setLineJoin(.round)
        c.cgContext.setLineDash(phase: 0, lengths: [4, 4])
        c.stroke(CGRect(x: 10, y: 10, width: 20, height: 12))
        c.cgContext.stroke(CGRect(x: 10, y: 25, width: 20, height: 3))
    }
    let points = [148, 164, 172, 184, 200].flatMap { y in
        [184, 216, 248, 280, 312, 344, 376, 408, 440].map { x in (x, y) }
    }
    r.record("border", pixels(im, points), as: .sample)
    r.record("corner", pixels(im, [(132,132),(164,164),(196,196)]), as: .sample)
    r.record("later", pixels(im, [(180,392),(212,392),(244,392),(276,392)]), as: .sample)
}
