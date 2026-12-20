// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_masking_mask_depth_4(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    func samples(_ points: [(Int, Int)]) {
        let p = c.data!.assumingMemoryBound(to: UInt8.self)
        r.record("samples", points.map { x, y in
            let offset = (c.height - 1 - y) * c.bytesPerRow + x * 4
            return (0..<4).map { Double(p[offset + $0]) / 255 }
        }, as: .sample)
    }
    let candidate_source = CGImage(width: 8, height: 2, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 32, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255, 40, 120, 200, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_m = CGImage(maskWidth: 8, height: 2, bitsPerComponent: 4, bitsPerPixel: 4, bytesPerRow: 4, provider: CGDataProvider(data: Data([1, 35, 69, 103, 137, 171, 205, 239]) as CFData)!, decode: nil, shouldInterpolate: false)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_result = source.masking(m)
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 0, y: 8, width: 64, height: 16))
    samples([(4, 20), (12, 20), (20, 20), (28, 20), (36, 20), (44, 20), (52, 20), (60, 20), (4, 12), (12, 12), (20, 12), (28, 12), (36, 12), (44, 12), (52, 12), (60, 12), (3, 3)])
}
