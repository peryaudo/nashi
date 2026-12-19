// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u04_restoration(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(24)
    c.setLineCap(.square)
    c.setLineJoin(.miter)
    c.setMiterLimit(10)
    c.setLineDash(phase: 0, lengths: [40, 40])
    c.saveGState()
    c.setStrokeColor(gray: 0.4, alpha: 0.5)
    c.setLineWidth(8)
    c.setLineCap(.butt)
    c.setLineJoin(.bevel)
    c.setMiterLimit(1)
    c.setLineDash(phase: 0, lengths: [])
    c.restoreGState()
    c.move(to: CGPoint(x: 32.5, y: 64.5))
    c.addLine(to: CGPoint(x: 56.5, y: 64.5))
    c.addLine(to: CGPoint(x: 56.5, y: 144.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(24, 64), (44, 72), (66, 54), (56, 88), (56, 100), (56, 132)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
