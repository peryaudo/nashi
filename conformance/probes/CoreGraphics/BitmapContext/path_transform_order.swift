// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_path_transform_order(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    let p = CGMutablePath()
    p.addRect(CGRect(x: 2, y: 2, width: 12, height: 12), transform: CGAffineTransform(translationX: 12, y: 12))
    c.scaleBy(x: 2, y: 2)
    c.addPath(p)
    c.fillPath()
    r.record("pixels", pixels([(8, 8), (20, 43), (36, 27), (55, 8)]), as: .sample)
    withExtendedLifetime(c) {}
}
