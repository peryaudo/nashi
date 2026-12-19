// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_clip_restricted_masked(_ r: Recorder) {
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
    let candidate_original = CGImage(width: 3, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 3, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([64, 128, 192]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("originalExists", candidate_original != nil)
    guard let original = candidate_original else { return }
    let candidate_inner = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([128]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("innerExists", candidate_inner != nil)
    guard let inner = candidate_inner else { return }
    let candidate_m = original.masking(inner)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    c.clip(to: CGRect(x: 8, y: 8, width: 48, height: 16), mask: m)
    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    c.fill(whole)
    samples([(12, 16), (20, 16), (28, 16), (36, 16), (44, 16), (52, 16), (3, 3)])
}
