// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_clip_gray_depth_2_padded_orders(_ r: Recorder) {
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
    let candidate_m = CGImage(width: 4, height: 3, bitsPerComponent: 2, bitsPerPixel: 2, bytesPerRow: 3, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([27, 165, 90, 228, 60, 195, 78, 165, 90]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    c.clip(to: CGRect(x: 0, y: 8, width: 32, height: 24), mask: m)
    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    c.fill(whole)
    samples([(4, 28), (12, 28), (20, 28), (28, 28), (4, 20), (12, 20), (20, 20), (28, 20), (4, 12), (12, 12), (20, 12), (28, 12), (3, 3)])
}
