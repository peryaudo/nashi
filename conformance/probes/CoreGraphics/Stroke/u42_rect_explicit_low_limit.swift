// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u42_rect_explicit_low_limit(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(8)
    c.setLineJoin(.miter)
    c.setMiterLimit(1)
    let rect = CGRect(x: 56.5, y: 48.5, width: 72, height: 80)
    c.stroke(rect, width: 40)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    // At each corner: miter-only, miter or round, any join, and outside.
    let corners: [(String, Int, Int, Int, Int)] = [
        ("lowerLeft", 56, 48, -1, -1), ("lowerRight", 128, 48, 1, -1),
        ("upperRight", 128, 128, 1, 1), ("upperLeft", 56, 128, -1, 1)
    ]
    for (key, x, y, dx, dy) in corners {
        let pixels = [17, 12, 7, 24].map { d in
            let offset = (c.height - 1 - (y + dy * d)) * c.bytesPerRow + (x + dx * d) * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(key, pixels, as: .sample)
    }
    withExtendedLifetime(c) {}
}
