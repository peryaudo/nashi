// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_intersection(_ r: Recorder) {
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
    c.setFillColor(red: 0.5, green: 0.75, blue: 1, alpha: 1)
    c.clip(to: CGRect(x: 0, y: 0, width: 44, height: 64))
    c.clip(to: CGRect(x: 20, y: 20, width: 44, height: 24))
    c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    r.record("clip", clipComponents(c.boundingBoxOfClipPath))
    r.record("pixels", pixels([(8, 8), (8, 55), (32, 32), (55, 8), (55, 55)]), as: .sample)
    withExtendedLifetime(c) {}
}
