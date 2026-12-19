// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_offset_ellipses(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func bounds() -> [Double] {
        let rect = c.boundingBoxOfClipPath
        return [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
    }
    c.addEllipse(in: CGRect(x: 5.25, y: 8.75, width: 40, height: 34))
    c.clip()
    r.record("first", bounds())
    c.addEllipse(in: CGRect(x: 24.75, y: 20.25, width: 36, height: 38))
    c.clip()
    r.record("intersection", bounds())
    c.translateBy(x: 3.25, y: -2.5)
    c.scaleBy(x: 1.5, y: 0.75)
    r.record("transformed", bounds())
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.fill(CGRect(x: -16, y: -16, width: 112, height: 112))
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    r.record("pixels", [(34, 31), (17, 39), (52, 18), (29, 24), (8, 8)].map { x, row in
        (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
    })
    withExtendedLifetime(c) {}
}
