// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u27_dash_ends_square(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(16)
    c.setLineCap(.square)
    c.setLineDash(phase: 0, lengths: [16, 32])
    c.move(to: CGPoint(x: 32.5, y: 64.5))
    c.addLine(to: CGPoint(x: 96.5, y: 64.5))
    c.strokePath()
    r.record("empty", c.isPathEmpty)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(52, 64), (60, 64), (40, 64), (72, 64)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
