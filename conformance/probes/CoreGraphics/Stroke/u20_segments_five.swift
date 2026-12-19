// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u20_segments_five(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(16)
    c.addRect(CGRect(x: 24, y: 120, width: 48, height: 32))
    c.strokeLineSegments(between: [CGPoint(x: 32, y: 32), CGPoint(x: 96, y: 32), CGPoint(x: 32, y: 96), CGPoint(x: 96, y: 96), CGPoint(x: 160, y: 160)])
    r.record("empty", c.isPathEmpty)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(64, 32), (64, 96), (160, 160), (96, 96), (128, 96), (96, 128), (128, 128), (24, 136)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
