// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_changed_transform(_ r: Recorder) {
    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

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

    UIGraphicsBeginImageContextWithOptions(CGSize(width: 40, height: 30), false, 2)
    defer { UIGraphicsEndImageContext() }
    let c = UIGraphicsGetCurrentContext()!
    c.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    c.fill(CGRect(x: 3, y: 3, width: 12, height: 12))
    let first = UIGraphicsGetImageFromCurrentImageContext()!
    c.translateBy(x: 10, y: 5)
    c.clip(to: CGRect(x: 0, y: 0, width: 4, height: 4))
    let second = UIGraphicsGetImageFromCurrentImageContext()!
    r.record("first", pixels(first, [(16,16),(50,40)]), as: .sample)
    r.record("second", pixels(second, [(16,16),(50,40)]), as: .sample)
    r.record("size", [sizeValues(first.size), sizeValues(second.size)])
}
