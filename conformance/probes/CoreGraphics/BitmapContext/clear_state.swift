// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clear_state(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    c.clip(to: CGRect(x: 0, y: 0, width: 40, height: 64))
    c.translateBy(x: 20, y: 20)
    c.setAlpha(0.25)
    c.setBlendMode(.copy)
    c.addRect(CGRect(x: 3, y: 3, width: 16, height: 20))
    c.clear(CGRect(x: 0, y: 0, width: 40, height: 40))
    r.record("pathEmpty", c.isPathEmpty)
    r.record("pixels", pixels([(8, 32), (25, 32), (35, 32), (48, 32), (32, 8)]), as: .sample)
    withExtendedLifetime(c) {}
}
