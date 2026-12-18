// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_format_big_endian(_ r: Recorder) {
    let c = CGContext(data: nil, width: 32, height: 32, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)!
    c.setFillColor(red: 0.25, green: 0.5, blue: 1, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 10, height: 32))
    c.setFillColor(red: 1, green: 0.25, blue: 0.5, alpha: 0.5)
    c.fill(CGRect(x: 12, y: 0, width: 10, height: 32))
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    r.record("pixels", [5, 16, 28].map { x in
        (0..<4).map { Double(bytes[16 * c.bytesPerRow + x * 4 + $0]) / 255 }
    }, as: .sample)
    withExtendedLifetime(c) {}
}
