// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_path_survives_state(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.saveGState()
    c.addRect(CGRect(x: 20, y: 20, width: 24, height: 24))
    c.restoreGState()
    r.record("beforeFill", c.isPathEmpty)
    c.fillPath()
    r.record("afterFill", c.isPathEmpty)
    r.record("pixels", pixels([(8, 8), (8, 55), (32, 32), (55, 8), (55, 55)]), as: .sample)
    withExtendedLifetime(c) {}
}
