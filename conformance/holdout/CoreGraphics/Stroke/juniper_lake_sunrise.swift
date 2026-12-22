// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_juniper_lake_sunrise(_ r: Recorder) {
    let c = CGContext(data: nil, width: 160, height: 160, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(44)
    c.move(to: CGPoint(x: 64.5, y: 70.5))
    c.addQuadCurve(to: CGPoint(x: 96.5, y: 70.5), control: CGPoint(x: 80.5, y: 122.5))
    c.move(to: CGPoint(x: 30.5, y: 82.5))
    c.addLine(to: CGPoint(x: 130.5, y: 82.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(80, 83), (89, 80), (71, 80), (77, 78), (80, 111), (2, 2), (156, 156)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
