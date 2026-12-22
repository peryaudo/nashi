// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u44_cubic_closed(_ r: Recorder) {
    let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(24)
    c.move(to: CGPoint(x: 52.5, y: 48.5))
    c.addCurve(to: CGPoint(x: 76.5, y: 48.5), control1: CGPoint(x: 52.5, y: 90.5), control2: CGPoint(x: 76.5, y: 90.5))
    c.closePath()
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(2, 124), (124, 124), (64, 80), (56, 78), (70, 54), (58, 54), (46, 54), (82, 54), (70, 42), (62, 42), (46, 42), (82, 42), (64, 42), (64, 74), (44, 38), (86, 40), (64, 64)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
