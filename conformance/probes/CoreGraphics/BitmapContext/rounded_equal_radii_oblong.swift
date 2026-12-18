// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_rounded_equal_radii_oblong(_ r: Recorder) {
    let c = CGContext(data: nil, width: 168, height: 88, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    // The corner samples distinguish (70, 40) from clamping both radii to 40.
    c.addPath(CGPath(roundedRect: CGRect(x: 4, y: 4, width: 160, height: 80), cornerWidth: 70, cornerHeight: 70, transform: nil))
    c.fillPath()
    r.record("pixels", pixels([(30, 9), (15, 28), (84, 44), (0, 44)]), as: .sample)
    withExtendedLifetime(c) {}
}
