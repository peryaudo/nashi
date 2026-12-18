// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_cedar_meadow_twilight(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.clip(to: CGRect(x: 16, y: 16, width: 32, height: 32))
    c.clip(to: CGRect(x: 16, y: 30, width: 32, height: 0))
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    r.record("pixels", pixels([(6, 6), (24, 24), (40, 40), (58, 58)]), as: .sample)
    withExtendedLifetime(c) {}
}
