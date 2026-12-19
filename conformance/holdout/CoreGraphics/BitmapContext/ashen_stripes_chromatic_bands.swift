// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_ashen_stripes_chromatic_bands(_ r: Recorder) {
    let c = CGContext(data: nil, width: 20, height: 20, bitsPerComponent: 8, bytesPerRow: 80, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    let automatic = CGContext(data: nil, width: 20, height: 20, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    r.record("automaticStride", automatic?.bytesPerRow)
    r.record("created", c != nil)
    guard let c else { return }
    r.record("bitsPerComponent", c.bitsPerComponent)
    r.record("bitsPerPixel", c.bitsPerPixel)
    r.record("bytesPerRow", c.bytesPerRow)
    r.record("alphaInfo", c.alphaInfo.rawValue)
    r.record("bitmapInfo", c.bitmapInfo.rawValue)
    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
    let pixelBytes = c.bitsPerPixel / 8
    func pixel(_ x: Int) -> [Int] {
        let offset = 10 * c.bytesPerRow + x * pixelBytes
        return (0..<pixelBytes).map { Int(bytes[offset + $0]) }
    }
    c.setFillColor(gray: 0.33, alpha: 0.8)
    c.fill(CGRect(x: 0, y: 0, width: 5, height: 20))
    c.setFillColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 0.7)
    c.fill(CGRect(x: 5, y: 0, width: 5, height: 20))
    c.setFillColor(red: 0.8, green: 0.1, blue: 0.4, alpha: 0.7)
    c.fill(CGRect(x: 10, y: 0, width: 5, height: 20))
    r.record("pixels", [2, 7, 12, 17].map(pixel))
    withExtendedLifetime(c) {}
}
