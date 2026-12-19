// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_key_restricted_keyed(_ r: Recorder) {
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
    c.setFillColor(red: 0.8, green: 0.2, blue: 0.4, alpha: 1)
    c.fill(whole)
    let candidate_original = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([125, 65, 10, 255, 100, 65, 10, 255, 150, 65, 10, 255, 125, 50, 10, 255, 125, 80, 10, 255, 125, 65, 0, 255, 125, 65, 20, 255, 99, 65, 10, 255, 151, 65, 10, 255, 125, 49, 10, 255, 125, 81, 10, 255, 125, 65, 21, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("originalExists", candidate_original != nil)
    guard let original = candidate_original else { return }
    let candidate_source = original.copy(maskingColorComponents: [100, 150, 50, 80, 0, 20])
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_result = source.copy(maskingColorComponents: [99, 99, 65, 65, 10, 10])
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 8, y: 8, width: 32, height: 24))
    samples([(12, 28), (20, 28), (28, 28), (36, 28), (12, 20), (20, 20), (28, 20), (36, 20), (12, 12), (20, 12), (28, 12), (36, 12), (3, 3), (48, 20), (20, 48)])
}
