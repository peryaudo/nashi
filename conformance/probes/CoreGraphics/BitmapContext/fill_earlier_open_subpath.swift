// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_fill_earlier_open_subpath(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.move(to: CGPoint(x: 4, y: 4))
    c.addLine(to: CGPoint(x: 40, y: 4))
    c.addLine(to: CGPoint(x: 4, y: 40))
    c.move(to: CGPoint(x: 44, y: 44))
    c.addRect(CGRect(x: 44, y: 44, width: 16, height: 16))
    c.fillPath()
    // Rows count from the top: inside the triangle, beyond its hypotenuse, inside the rectangle.
    r.record("pixels", pixels([(12, 51), (32, 31), (52, 11)]), as: .sample)
    withExtendedLifetime(c) {}
}
