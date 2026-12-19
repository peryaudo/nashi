// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_rotated_polygons(_ r: Recorder) {
    for (index, offset) in [CGFloat(6), 20].enumerated() {
        let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        func bounds() -> [Double] {
            let rect = c.boundingBoxOfClipPath
            return [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
        }
        c.translateBy(x: 32.25, y: 25.5)
        c.rotate(by: .pi / 4)
        c.addRect(CGRect(x: -18, y: -8, width: 36, height: 16))
        c.clip()
        r.record("first_\(index)", bounds())
        c.addRect(CGRect(x: -18, y: -8 + offset, width: 36, height: 16))
        c.clip()
        r.record("intersection_\(index)", bounds())
        c.rotate(by: -.pi / 4)
        c.translateBy(x: 2.5, y: -3.25)
        r.record("transformed_\(index)", bounds())
        c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
        c.fill(CGRect(x: -64, y: -64, width: 128, height: 128))
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        r.record("pixels_\(index)", [(30, 36), (36, 41), (20, 25), (5, 5)].map { x, row in
            (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
        })
        withExtendedLifetime(c) {}
    }
}
