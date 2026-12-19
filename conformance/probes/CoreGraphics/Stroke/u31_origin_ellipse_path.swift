// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u31_origin_ellipse_path(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(8)
    c.setLineDash(phase: 0, lengths: [20.94, 1000])
    c.addEllipse(in: CGRect(x: 68, y: 68, width: 40, height: 40))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(106, 94), (94, 106), (81, 106), (69, 94), (69, 81), (81, 69), (94, 69), (106, 81)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
