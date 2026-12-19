// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_clip_state_nested_restore(_ r: Recorder) {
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
    let candidate_m = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([10, 30, 50, 70, 90, 110, 130, 150, 170, 190, 210, 230]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_n = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([128]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("nExists", candidate_n != nil)
    guard let n = candidate_n else { return }
    c.clip(to: CGRect(x: 8, y: 8, width: 32, height: 24), mask: m)
    c.saveGState()
    c.clip(to: CGRect(x: 8, y: 8, width: 32, height: 24), mask: n)
    c.restoreGState()
    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    c.fill(whole)
    samples([(12, 28), (20, 28), (28, 28), (36, 28), (12, 20), (20, 20), (28, 20), (36, 20), (12, 12), (20, 12), (28, 12), (36, 12), (3, 3), (48, 20), (20, 48)])
}
