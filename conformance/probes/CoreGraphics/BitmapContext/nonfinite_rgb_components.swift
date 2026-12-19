// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_nonfinite_rgb_components(_ r: Recorder) {
    var results: [[Int]] = []
    for value in [CGFloat.nan, .infinity, -.infinity] {
        let c = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
        c.setFillColor(red: value, green: 0.5, blue: 0.75, alpha: 0.6)
        c.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        results.append((0..<4).map { Int(bytes[8 * c.bytesPerRow + 32 + $0]) })
        withExtendedLifetime(c) {}
    }
    r.record("pixels", results)
}
