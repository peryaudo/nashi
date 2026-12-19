// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_nonfinite_path_rectangles(_ r: Recorder) {
    for (valueIndex, value) in [CGFloat.nan, .infinity, -.infinity].enumerated() {
        let rects = [CGRect(x: value, y: 12, width: 40, height: 40),
                     CGRect(x: 12, y: value, width: 40, height: 40),
                     CGRect(x: 12, y: 12, width: value, height: 40),
                     CGRect(x: 12, y: 12, width: 40, height: value)]
        for (rectIndex, rect) in rects.enumerated() {
            for construction in 0..<3 {
                let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                if construction == 0 {
                    c.addRect(rect)
                } else if construction == 1 {
                    c.addPath(CGPath(rect: rect, transform: nil))
                } else {
                    let path = CGMutablePath()
                    path.addRect(rect)
                    c.addPath(path)
                }
                let key = "\(valueIndex)_\(rectIndex)_\(construction)"
                r.record("empty_\(key)", c.isPathEmpty)
                c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
                c.fillPath()
                r.record("consumed_\(key)", c.isPathEmpty)
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                r.record("pixels_\(key)", [(6, 6), (20, 20), (32, 32), (56, 56), (56, 32), (32, 6)].map { x, row in
                    (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
                })
                withExtendedLifetime(c) {}
            }
        }
    }
}
