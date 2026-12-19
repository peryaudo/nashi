// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_masking_restricted_mask_masked(_ r: Recorder) {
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
    let candidate_source = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([40, 30, 200, 255, 100, 30, 150, 255, 160, 30, 100, 255, 220, 30, 50, 255, 40, 120, 200, 255, 100, 120, 150, 255, 160, 120, 100, 255, 220, 120, 50, 255, 40, 210, 200, 255, 100, 210, 150, 255, 160, 210, 100, 255, 220, 210, 50, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_original = CGImage(width: 3, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 3, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([64, 128, 192]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("originalExists", candidate_original != nil)
    guard let original = candidate_original else { return }
    let candidate_inner = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([128]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("innerExists", candidate_inner != nil)
    guard let inner = candidate_inner else { return }
    let candidate_m = original.masking(inner)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_result = source.masking(m)
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 8, y: 8, width: 32, height: 24))
    samples([(12, 28), (20, 28), (28, 28), (36, 28), (12, 20), (20, 20), (28, 20), (36, 20), (12, 12), (20, 12), (28, 12), (36, 12), (3, 3), (48, 20), (20, 48)])
}
