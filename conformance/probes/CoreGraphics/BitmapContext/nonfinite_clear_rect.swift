// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_nonfinite_clear_rect(_ r: Recorder) {
    var results: [[[Int]]] = []
    for value in [CGFloat.nan, .infinity, -.infinity] {
        let rects = [CGRect(x: value, y: 0, width: 16, height: 16),
                     CGRect(x: 0, y: value, width: 16, height: 16),
                     CGRect(x: 0, y: 0, width: value, height: 16),
                     CGRect(x: 0, y: 0, width: 16, height: value)]
        for rect in rects {
            let c = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.setFillColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
            c.clear(rect)
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            results.append([(4, 4), (8, 8), (12, 12)].map { x, row in
                (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
            })
            withExtendedLifetime(c) {}
        }
    }
    r.record("pixels", results)
}
