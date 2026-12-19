// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_nonfinite_rounded_radii(_ r: Recorder) {
    let rect = CGRect(x: 4, y: 4, width: 56, height: 56)
    for (index, value) in [CGFloat.nan, .infinity, -.infinity].enumerated() {
        for (axis, radii) in [(value, CGFloat(24)), (CGFloat(24), value)].enumerated() {
            for construction in 0..<2 {
                let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                if construction == 0 {
                    c.addPath(CGPath(roundedRect: rect, cornerWidth: radii.0, cornerHeight: radii.1, transform: nil))
                } else {
                    let path = CGMutablePath()
                    path.addRoundedRect(in: rect, cornerWidth: radii.0, cornerHeight: radii.1)
                    c.addPath(path)
                }
                let key = "\(index)_\(axis)_\(construction)"
                r.record("empty_\(key)", c.isPathEmpty)
                c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
                c.fillPath()
                r.record("consumed_\(key)", c.isPathEmpty)
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                r.record("pixels_\(key)", [(8, 8), (32, 8), (8, 32), (32, 32), (1, 32)].map { x, row in
                    (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
                })
                withExtendedLifetime(c) {}
            }
        }
    }
}
