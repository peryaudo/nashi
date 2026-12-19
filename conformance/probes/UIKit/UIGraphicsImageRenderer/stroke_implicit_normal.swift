// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_stroke_implicit_normal(_ r: Recorder) {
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
    f.scale = 4
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let im = renderer.image { c in
        let cg = c.cgContext
        cg.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        cg.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
        cg.setBlendMode(.normal)
        cg.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.5)
        cg.setStrokeColor(red: 1, green: 0, blue: 0, alpha: 0.5)
        cg.setLineWidth(4)
        c.stroke(CGRect(x: 10, y: 10, width: 20, height: 12))
    }
    r.record("pixels", pixels(im, [(42,60),(48,60),(80,60),(16,16)]), as: .sample)
}
