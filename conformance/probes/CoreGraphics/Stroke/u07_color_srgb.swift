// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u07_color_srgb(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let ink: CGColor = CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [0.8, 0.3, 0.1, 0.7])!
    c.setStrokeColor(ink)
    c.setLineWidth(12)
    c.move(to: CGPoint(x: 32.5, y: 64.5))
    c.addLine(to: CGPoint(x: 96.5, y: 64.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(64, 64), (64, 76)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
