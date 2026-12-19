// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_masking_mask_depth_16(_ r: Recorder) {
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
    let candidate_source = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([40, 120, 200, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_m = CGImage(width: 4, height: 1, bitsPerComponent: 16, bitsPerPixel: 16, bytesPerRow: 8, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue | CGBitmapInfo.byteOrder16Big.rawValue), provider: CGDataProvider(data: Data([0, 0, 64, 0, 128, 0, 255, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_result = source.masking(m)
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 0, y: 8, width: 32, height: 8))
    samples([(4, 12), (12, 12), (20, 12), (28, 12), (3, 3)])
}
