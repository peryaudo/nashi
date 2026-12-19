// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u39_open_fillstroke(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
    c.setLineWidth(16)
    c.move(to: CGPoint(x: 32.5, y: 32.5))
    c.addLine(to: CGPoint(x: 112.5, y: 32.5))
    c.addLine(to: CGPoint(x: 112.5, y: 112.5))
    c.drawPath(using: .fillStroke)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(64, 70), (70, 64), (64, 32), (112, 64), (20, 20)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
