// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_bounds_transformed(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func clipComponents(_ rect: CGRect) -> [Double] {
        [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)]
    }
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    r.record("initial", clipComponents(c.boundingBoxOfClipPath))
    c.scaleBy(x: 2, y: 2)
    r.record("scaled", clipComponents(c.boundingBoxOfClipPath))
    c.rotate(by: .pi / 2)
    r.record("rotated", clipComponents(c.boundingBoxOfClipPath))
    c.fill(CGRect(x: 0, y: -32, width: 32, height: 32))
    r.record("pixels", pixels([(8, 8), (8, 55), (32, 32), (55, 8), (55, 55)]), as: .sample)
    withExtendedLifetime(c) {}
}
