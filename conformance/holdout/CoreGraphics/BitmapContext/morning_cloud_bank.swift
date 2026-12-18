// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_morning_cloud_bank(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 0.25, green: 1, blue: 0.5, alpha: 1)
    c.addPath(CGPath(roundedRect: CGRect(x: 2, y: 2, width: 60, height: 60), cornerWidth: 24, cornerHeight: 24, transform: nil))
    c.fillPath()
    r.record("pixels", pixels([(7, 7), (7, 56), (32, 32), (32, 7), (0, 32)]), as: .sample)
    withExtendedLifetime(c) {}
}
