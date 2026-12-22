// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_russet_meadow_harbor(_ r: Recorder) {
    let c = CGContext(data: nil, width: 160, height: 160, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(30)
    c.move(to: CGPoint(x: 66.5, y: 72.5))
    c.addQuadCurve(to: CGPoint(x: 94.5, y: 72.5), control: CGPoint(x: 80.5, y: 120.5))
    c.move(to: CGPoint(x: 128.5, y: 88.5))
    c.addLine(to: CGPoint(x: 32.5, y: 88.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(2, 2), (156, 2), (44, 90), (116, 90), (80, 92), (92, 92), (98, 58), (62, 58), (86, 106), (78, 106), (80, 90), (80, 78)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
