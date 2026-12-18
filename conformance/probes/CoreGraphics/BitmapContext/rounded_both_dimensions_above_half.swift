// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_rounded_both_dimensions_above_half(_ r: Recorder) {
    let c = CGContext(data: nil, width: 168, height: 88, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    // Independent clamping gives (80, 40); proportional reduction gives (60, 40).
    c.addPath(CGPath(roundedRect: CGRect(x: 4, y: 4, width: 160, height: 80), cornerWidth: 120, cornerHeight: 80, transform: nil))
    c.fillPath()
    r.record("pixels", pixels([(35, 10), (24, 27), (84, 44), (0, 44)]), as: .sample)
    withExtendedLifetime(c) {}
}
