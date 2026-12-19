// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_default_colors(_ r: Recorder) {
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
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 40, height: 30), false, 4)
    defer { UIGraphicsEndImageContext() }
    let c = UIGraphicsGetCurrentContext()!
    c.fill(CGRect(x: 3, y: 4, width: 12, height: 10))
    c.setLineWidth(4)
    c.stroke(CGRect(x: 22, y: 7, width: 12, height: 14))
    let im = UIGraphicsGetImageFromCurrentImageContext()!
    r.record("pixels", pixels(im, [(32,32),(88,56),(112,56),(12,96)]), as: .sample)
}
