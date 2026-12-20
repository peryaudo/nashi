// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_key_range_negative_infinity_minimum(_ r: Recorder) {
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
    let candidate_source = CGImage(width: 5, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 20, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([0, 65, 10, 255, 64, 65, 10, 255, 128, 65, 10, 255, 192, 65, 10, 255, 255, 65, 10, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_result = source.copy(maskingColorComponents: [-CGFloat.infinity, 128, 50, 80, 0, 20])
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 8, y: 8, width: 40, height: 8))
    samples([(12, 12), (20, 12), (28, 12), (36, 12), (44, 12), (3, 3)])
}
