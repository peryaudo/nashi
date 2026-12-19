// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_fill_path_singular_ctm(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
    c.addRect(CGRect(x: 16, y: 16, width: 32, height: 32))
    c.saveGState()
    c.scaleBy(x: 0, y: 1)
    r.record("before", c.isPathEmpty)
    c.fillPath()
    r.record("after", c.isPathEmpty)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    r.record("pixels", [(8, 8), (24, 24), (32, 32), (40, 40), (56, 56)].map { x, row in
        (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
    })
    c.restoreGState()
    withExtendedLifetime(c) {}
}
