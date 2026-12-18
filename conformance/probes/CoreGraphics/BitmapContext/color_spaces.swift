// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_color_spaces(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    func pixels(_ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
    let gray = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    c.setFillColor(CGColor(colorSpace: rgb, components: [0.2, 0.5, 0.8, 1])!)
    c.fill(CGRect(x: 0, y: 0, width: 20, height: 64))
    c.setFillColor(CGColor(colorSpace: gray, components: [0.5, 1])!)
    c.fill(CGRect(x: 20, y: 0, width: 24, height: 64))
    r.record("pixels", pixels([(8, 8), (8, 55), (32, 32), (55, 8), (55, 55)]), as: .sample)
    withExtendedLifetime(c) {}
}
