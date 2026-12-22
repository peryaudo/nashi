// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u44_quad_wide_closed(_ r: Recorder) {
    let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(40)
    c.move(to: CGPoint(x: 52.5, y: 56.5))
    c.addQuadCurve(to: CGPoint(x: 76.5, y: 56.5), control: CGPoint(x: 64.5, y: 96.5))
    c.closePath()
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(68, 66), (62, 58), (64, 72), (68, 60), (56, 63), (44, 67), (2, 2), (124, 124)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    let outline = (55...61).flatMap { y in
        (60...66).map { x in
            let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    r.record("outline", outline, as: .sample)
    withExtendedLifetime(c) {}
}
