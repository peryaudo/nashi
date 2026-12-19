// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_u31_origin_rect_path(_ r: Recorder) {
    let c = CGContext(data: nil, width: 192, height: 192, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setStrokeColor(red: 0.8, green: 0.3, blue: 0.1, alpha: 1)
    c.setLineWidth(8)
    c.setLineDash(phase: 0, lengths: [30, 1000])
    c.addRect(CGRect(x: 64, y: 64, width: 48, height: 48))
    c.strokePath()
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let points: [(Int, Int)] = [(68, 64), (74, 64), (84, 64), (92, 64), (102, 64), (108, 64), (112, 68), (112, 74), (112, 84), (112, 92), (112, 102), (112, 108), (108, 112), (102, 112), (92, 112), (84, 112), (74, 112), (68, 112), (64, 108), (64, 102), (64, 92), (64, 84), (64, 74), (64, 68)]
    let pixels = points.map { x, y in
        let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record("pixels", pixels, as: .sample)
    withExtendedLifetime(c) {}
}
