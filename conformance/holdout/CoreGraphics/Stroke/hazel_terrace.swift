// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_hazel_terrace(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setFillColor(red: 0.2, green: 0.6, blue: 0.4, alpha: 1)
    c.setLineWidth(16)
    c.addRect(CGRect(x: 32, y: 32, width: 128, height: 128))
    c.addRect(CGRect(x: 64, y: 64, width: 64, height: 64))
    c.drawPath(using: .eoFillStroke)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(96, 96), (67, 96), (48, 96), (35, 96), (16, 96)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
