// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_clip_current_path(_ r: Recorder) {
    let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    let candidate_m = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([10, 30, 50, 70, 90, 110, 130, 150, 170, 190, 210, 230]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    c.addRect(CGRect(x: 12, y: 12, width: 12, height: 12))
    c.clip(to: CGRect(x: 8, y: 8, width: 32, height: 24), mask: m)
    r.record("pathEmpty", c.isPathEmpty)
}
