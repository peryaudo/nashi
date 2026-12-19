// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u05_late_attributes(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.move(to: CGPoint(x: 32.5, y: 64.5))
    c.addLine(to: CGPoint(x: 96.5, y: 64.5))
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(16)
    c.setLineCap(.square)
    c.setLineDash(phase: 0, lengths: [24, 32])
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(26, 64), (44, 69), (72, 64), (92, 64), (44, 77)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
