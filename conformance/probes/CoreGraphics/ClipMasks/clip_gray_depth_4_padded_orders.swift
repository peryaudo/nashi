// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_clip_gray_depth_4_padded_orders(_ r: Recorder) {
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
    let candidate_m = CGImage(width: 8, height: 6, bitsPerComponent: 4, bitsPerPixel: 4, bytesPerRow: 6, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([1, 35, 69, 103, 165, 90, 137, 171, 205, 239, 60, 195, 254, 220, 186, 152, 165, 90, 118, 84, 50, 16, 60, 195, 20, 122, 208, 54, 165, 90, 156, 242, 88, 190, 60, 195]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    c.clip(to: CGRect(x: 0, y: 8, width: 64, height: 48), mask: m)
    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    c.fill(whole)
    samples([(4, 52), (12, 52), (20, 52), (28, 52), (36, 52), (44, 52), (52, 52), (60, 52), (4, 44), (12, 44), (20, 44), (28, 44), (36, 44), (44, 44), (52, 44), (60, 44), (4, 36), (12, 36), (20, 36), (28, 36), (36, 36), (44, 36), (52, 36), (60, 36), (4, 28), (12, 28), (20, 28), (28, 28), (36, 28), (44, 28), (52, 28), (60, 28), (4, 20), (12, 20), (20, 20), (28, 20), (36, 20), (44, 20), (52, 20), (60, 20), (4, 12), (12, 12), (20, 12), (28, 12), (36, 12), (44, 12), (52, 12), (60, 12), (3, 3)])
}
