// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_azure_cedar_hill(_ r: Recorder) {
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

    for same in [true, false] {
        let inner = same ? renderer : UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30), format: f)
        let im = renderer.image { c in
            let nested = inner.image { d in
                r.record("distinct_" + String(same), c.cgContext !== d.cgContext)
                d.cgContext.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
                d.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
            }
            r.record("inner_" + String(same), pixels(nested, [(16,16),(50,40)]), as: .sample)
            r.record("restored_" + String(same), UIGraphicsGetCurrentContext() === c.cgContext)
            c.cgContext.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
            c.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
        }
        r.record("outer_" + String(same), pixels(im, [(16,16),(50,40)]), as: .sample)
    }
}
