// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u44_quad_crossed_down(_ r: Recorder) {
    let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(24)
    c.move(to: CGPoint(x: 52.5, y: 56.5))
    c.addQuadCurve(to: CGPoint(x: 76.5, y: 56.5), control: CGPoint(x: 64.5, y: 96.5))
    c.move(to: CGPoint(x: 70.5, y: 108.5))
    c.addLine(to: CGPoint(x: 70.5, y: 24.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(2, 2), (2, 124), (70, 40), (72, 98), (68, 76), (74, 70), (50, 64), (52, 72), (46, 46), (42, 54), (72, 46), (78, 52), (64, 72), (64, 62)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
