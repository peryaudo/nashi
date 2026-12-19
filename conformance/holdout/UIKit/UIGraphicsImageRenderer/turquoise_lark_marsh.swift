// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_turquoise_lark_marsh(_ r: Recorder) {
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

    let im = renderer.image { c in
        UIColor(red: 0, green: 0, blue: 1, alpha: 1).setFill()
        UIGraphicsBeginImageContextWithOptions(CGSize(width: 24, height: 16), false, 2)
        UIColor(red: 0, green: 1, blue: 0, alpha: 1).set()
        let inner = UIGraphicsGetCurrentContext()!
        inner.fill(CGRect(x: 3, y: 3, width: 10, height: 10))
        r.record("inner", pixels(UIGraphicsGetImageFromCurrentImageContext()!, [(14,14),(40,26)]), as: .sample)
        UIGraphicsEndImageContext()
        c.fill(CGRect(x: 3, y: 3, width: 10, height: 10))
    }
    r.record("outer", pixels(im, [(14,14),(40,26)]), as: .sample)
}
