// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_rounded_one_dimension_above_half(_ r: Recorder) {
    let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    // The samples distinguish independently clamped radii (60, 24) from proportional reduction (60, 15).
    c.addPath(CGPath(roundedRect: CGRect(x: 4, y: 4, width: 120, height: 120), cornerWidth: 96, cornerHeight: 24, transform: nil))
    c.fillPath()
    r.record("pixels", pixels([(10, 14), (31, 9), (64, 64), (0, 64)]), as: .sample)
    withExtendedLifetime(c) {}
}
