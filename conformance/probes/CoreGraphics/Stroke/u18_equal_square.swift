// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u18_equal_square(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(24)
    c.setLineCap(.square)
    c.move(to: CGPoint(x: 64.5, y: 64.5))
    c.addLine(to: CGPoint(x: 64.5, y: 64.5))
    c.strokePath()
    r.record("empty", c.isPathEmpty)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(64, 64), (70, 64), (78, 64), (50, 64), (64, 78), (64, 50), (71, 71), (57, 71), (71, 57), (57, 57), (74, 74), (54, 74), (74, 54), (54, 54), (84, 64), (64, 84)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
