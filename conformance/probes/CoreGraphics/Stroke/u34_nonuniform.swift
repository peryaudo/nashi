// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u34_nonuniform(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.scaleBy(x: 4, y: 1)
    c.setLineWidth(8)
    c.setLineCap(.round)
    c.move(to: CGPoint(x: 8, y: 32))
    c.addLine(to: CGPoint(x: 8, y: 96))
    c.move(to: CGPoint(x: 16, y: 128))
    c.addLine(to: CGPoint(x: 32, y: 128))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(44, 64), (32, 64), (96, 134), (138, 128), (146, 128)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
