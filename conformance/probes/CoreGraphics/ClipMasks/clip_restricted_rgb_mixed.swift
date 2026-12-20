// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_clip_restricted_rgb_mixed(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    let whole = CGRect(x: 0, y: 0, width: 64, height: 64)
    func samples(_ points: [(Int, Int)]) {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        r.record("samples", points.map { x, y in
            let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
            return (0..<4).map { Double(p[offset + $0]) / 255 }
        }, as: .sample)
    }
    let candidate_m = CGImage(width: 8, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 32, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([255, 255, 0, 255, 0, 255, 255, 255, 255, 0, 255, 255, 128, 0, 0, 255, 0, 128, 0, 255, 0, 0, 128, 255, 64, 128, 192, 255, 192, 128, 64, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    c.clip(to: CGRect(x: 0, y: 8, width: 64, height: 16), mask: m)
    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    c.fill(whole)
    samples([(4, 16), (12, 16), (20, 16), (28, 16), (36, 16), (44, 16), (52, 16), (60, 16), (3, 3)])
}
