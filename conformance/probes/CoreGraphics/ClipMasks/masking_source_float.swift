// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_masking_source_float(_ r: Recorder) {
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
    let candidate_source = CGImage(width: 3, height: 1, bitsPerComponent: 32, bitsPerPixel: 128, bytesPerRow: 48, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder32Little.rawValue), provider: CGDataProvider(data: Data([205, 204, 76, 62, 154, 153, 25, 63, 0, 0, 128, 63, 0, 0, 128, 63, 205, 204, 76, 62, 154, 153, 25, 63, 0, 0, 128, 63, 0, 0, 128, 63, 205, 204, 76, 62, 154, 153, 25, 63, 0, 0, 128, 63, 0, 0, 128, 63]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_m = CGImage(width: 3, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 3, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([0, 128, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_result = source.masking(m)
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 8, y: 8, width: 24, height: 8))
    samples([(12, 12), (20, 12), (28, 12), (3, 3)])
}
