// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u40_mode_eofillstroke(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setFillColor(red: 0.1, green: 0.7, blue: 0.3, alpha: 1)
    c.setLineWidth(12)
    c.addRect(CGRect(x: 24.5, y: 24.5, width: 112, height: 112))
    c.addRect(CGRect(x: 56.5, y: 56.5, width: 48, height: 48))
    c.drawPath(using: .eoFillStroke)
    r.record("empty", c.isPathEmpty)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(80, 80), (59, 80), (40, 80), (27, 80), (16, 80)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
