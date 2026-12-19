// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_masking_size_larger(_ r: Recorder) {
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
    let candidate_m = CGImage(width: 8, height: 6, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 8, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, 90, 95, 100, 105, 110, 115, 120, 125, 130, 135, 140, 145, 150, 155, 160, 165, 170, 175, 180, 185, 190, 195, 200, 205, 210, 215, 220, 225, 230, 235, 240, 245]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_result = source.masking(m)
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }

    c.draw(result, in: CGRect(x: 8, y: 8, width: 32, height: 24))
    samples([(10, 30), (14, 30), (18, 30), (22, 30), (26, 30), (30, 30), (34, 30), (38, 30), (10, 26), (14, 26), (18, 26), (22, 26), (26, 26), (30, 26), (34, 26), (38, 26), (10, 22), (14, 22), (18, 22), (22, 22), (26, 22), (30, 22), (34, 22), (38, 22), (10, 18), (14, 18), (18, 18), (22, 18), (26, 18), (30, 18), (34, 18), (38, 18), (10, 14), (14, 14), (18, 14), (22, 14), (26, 14), (30, 14), (34, 14), (38, 14), (10, 10), (14, 10), (18, 10), (22, 10), (26, 10), (30, 10), (34, 10), (38, 10), (3, 3)])
}
