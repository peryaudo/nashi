// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_mutable_rounded_absolute_winding(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    // Explicit counterclockwise enclosing polygon in the bitmap's user space.
    c.move(to: CGPoint(x: 4, y: 4))
    c.addLine(to: CGPoint(x: 60, y: 4))
    c.addLine(to: CGPoint(x: 60, y: 60))
    c.addLine(to: CGPoint(x: 4, y: 60))
    c.closePath()
    let p = CGMutablePath()
    p.addRoundedRect(in: CGRect(x: 20, y: 20, width: 24, height: 24), cornerWidth: 6, cornerHeight: 6)
    c.addPath(p)
    c.fillPath(using: .winding)
    r.record("pixels", pixels([(0, 32), (12, 32), (32, 32), (52, 32)]), as: .sample)
    withExtendedLifetime(c) {}
}
