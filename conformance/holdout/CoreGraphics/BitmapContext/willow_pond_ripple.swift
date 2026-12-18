// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_willow_pond_ripple(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 0.25, green: 1, blue: 0.5, alpha: 1)
    c.addEllipse(in: CGRect(x: 4, y: 4, width: 56, height: 56))
    c.clip()
    r.record("pathEmpty", c.isPathEmpty)
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    r.record("pixels", pixels([(9, 9), (9, 54), (31, 31), (54, 9), (54, 54)]), as: .sample)
    withExtendedLifetime(c) {}
}
