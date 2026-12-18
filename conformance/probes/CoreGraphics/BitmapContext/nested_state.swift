// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_nested_state(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.setFillColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.setAlpha(0.75)
    c.saveGState()
    c.translateBy(x: 20, y: 0)
    c.clip(to: CGRect(x: 0, y: 0, width: 24, height: 64))
    c.setFillColor(red: 0, green: 0.25, blue: 1, alpha: 0.5)
    c.setAlpha(0.5)
    c.saveGState()
    c.setBlendMode(.copy)
    c.setAlpha(0)
    c.restoreGState()
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    c.restoreGState()
    c.fill(CGRect(x: 0, y: 0, width: 16, height: 64))
    r.record("pixels", pixels([(8, 8), (8, 55), (32, 32), (55, 8), (55, 55)]), as: .sample)
    withExtendedLifetime(c) {}
}
