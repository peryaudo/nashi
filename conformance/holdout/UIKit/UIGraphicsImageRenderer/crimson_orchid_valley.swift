// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_crimson_orchid_valley(_ r: Recorder) {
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
    let old = UIGraphicsGetCurrentContext()
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 20, height: 16), false, 2)
    defer { UIGraphicsEndImageContext() }
    let outer = UIGraphicsGetCurrentContext()!
    outer.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
    outer.fill(CGRect(x: 3, y: 3, width: 10, height: 8))
    let first = UIGraphicsGetImageFromCurrentImageContext()!
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 12, height: 10), true, 1)
    r.record("distinct", UIGraphicsGetCurrentContext() !== outer)
    UIGraphicsEndImageContext()
    r.record("restored", UIGraphicsGetCurrentContext() === outer)
    outer.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
    outer.fill(CGRect(x: 3, y: 3, width: 10, height: 8))
    r.record("first", pixels(first, [(12,12),(32,24)]), as: .sample)
    r.record("last", pixels(UIGraphicsGetImageFromCurrentImageContext()!, [(12,12),(32,24)]), as: .sample)
    r.record("outerDistinct", outer !== old)
}
