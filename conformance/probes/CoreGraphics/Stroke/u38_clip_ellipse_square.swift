// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u38_clip_ellipse_square(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.addEllipse(in: CGRect(x: 48, y: 20, width: 64, height: 120))
    c.clip(using: .winding)
    c.setLineWidth(24)
    c.setLineCap(.square)
    c.setLineDash(phase: 0, lengths: [16, 40])
    c.move(to: CGPoint(x: 24.5, y: 80.5))
    c.addLine(to: CGPoint(x: 120.5, y: 80.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(44, 80), (50, 80), (50, 90), (62, 80), (70, 80), (70, 90), (88, 80), (104, 80), (116, 80)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
