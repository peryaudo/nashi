// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u30_seam_meeting(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(16)
    c.setLineCap(.butt)
    c.setLineJoin(.miter)
    c.setMiterLimit(10)
    c.setLineDash(phase: 0, lengths: [50, 30])
    c.move(to: CGPoint(x: 48.5, y: 48.5))
    c.addLine(to: CGPoint(x: 112.5, y: 48.5))
    c.addLine(to: CGPoint(x: 112.5, y: 112.5))
    c.addLine(to: CGPoint(x: 48.5, y: 112.5))
    c.closePath()
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(42, 42), (54, 42), (42, 54), (54, 54), (80, 48), (106, 48), (48, 80)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
