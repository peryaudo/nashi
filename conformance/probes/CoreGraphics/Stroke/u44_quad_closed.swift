// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u44_quad_closed(_ r: Recorder) {
    let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(24)
    c.move(to: CGPoint(x: 52.5, y: 56.5))
    c.addQuadCurve(to: CGPoint(x: 76.5, y: 56.5), control: CGPoint(x: 64.5, y: 96.5))
    c.closePath()
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(2, 124), (124, 124), (64, 78), (72, 76), (72, 62), (56, 62), (70, 50), (58, 50), (82, 62), (46, 62), (46, 50), (84, 50), (64, 48), (42, 48), (86, 48), (64, 66), (64, 62), (64, 72)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
