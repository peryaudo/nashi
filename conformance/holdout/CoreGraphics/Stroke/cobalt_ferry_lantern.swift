// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_cobalt_ferry_lantern(_ r: Recorder) {
    let c = CGContext(data: nil, width: 128, height: 128, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 0.5)
    c.setLineWidth(28)
    c.addArc(center: CGPoint(x: 64.5, y: 64.5), radius: 5, startAngle: .pi, endAngle: 2 * .pi, clockwise: false)
    c.closePath()
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(2, 2), (124, 2), (52, 58), (76, 58), (52, 72), (76, 72), (64, 58), (72, 50), (64, 68), (48, 74), (66, 76), (80, 74)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
