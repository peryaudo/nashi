// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u14_explicit_limit_10(_ r: Recorder) {
    let c = CGContext(data: nil, width: 256, height: 256, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(12)
    c.setMiterLimit(10)
    c.move(to: CGPoint(x: 86.5, y: 77.001256289338))
    c.addLine(to: CGPoint(x: 96.5, y: 176.5))
    c.addLine(to: CGPoint(x: 106.5, y: 77.001256289338))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(96, 206), (96, 170), (64, 176)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
