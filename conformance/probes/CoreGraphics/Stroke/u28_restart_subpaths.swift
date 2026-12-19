// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u28_restart_subpaths(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(8)
    c.setLineDash(phase: 0, lengths: [16, 16])
    c.move(to: CGPoint(x: 32.5, y: 32.5))
    c.addLine(to: CGPoint(x: 56.5, y: 32.5))
    c.move(to: CGPoint(x: 32.5, y: 96.5))
    c.addLine(to: CGPoint(x: 96.5, y: 96.5))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(36, 96), (52, 96), (36, 32), (52, 32)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
