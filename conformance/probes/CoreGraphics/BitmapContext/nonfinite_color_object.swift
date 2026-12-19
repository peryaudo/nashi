// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_nonfinite_color_object(_ r: Recorder) {
    var created: [Bool] = []
    var results: [[Int]] = []
    for value in [CGFloat.nan, .infinity, -.infinity] {
        let c = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        for components in [[value, 0.5, 0.75, 0.6], [0.25, 0.5, 0.75, value]] {
            c.clear(CGRect(x: 0, y: 0, width: 16, height: 16))
            c.setFillColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
            let color = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: components)
            created.append(color != nil)
            if let color { c.setFillColor(color) }
            c.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            results.append((0..<4).map { Int(bytes[8 * c.bytesPerRow + 32 + $0]) })
        }
        withExtendedLifetime(c) {}
    }
    r.record("created", created)
    r.record("pixels", results)
}
