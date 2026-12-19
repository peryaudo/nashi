// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_masking_metadata(_ r: Recorder) {
    let candidate_source = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([40, 30, 200, 255, 100, 30, 150, 255, 160, 30, 100, 255, 220, 30, 50, 255, 40, 120, 200, 255, 100, 120, 150, 255, 160, 120, 100, 255, 220, 120, 50, 255, 40, 210, 200, 255, 100, 210, 150, 255, 160, 210, 100, 255, 220, 210, 50, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_m = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: CGDataProvider(data: Data([10, 30, 50, 70, 90, 110, 130, 150, 170, 190, 210, 230]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("mExists", candidate_m != nil)
    guard let m = candidate_m else { return }
    let candidate_result = source.masking(m)
    r.record("resultExists", candidate_result != nil)
    guard let result = candidate_result else { return }
    r.record("dimensions", [result.width, result.height, result.bitsPerComponent, result.bitsPerPixel, result.bytesPerRow])
    r.record("alpha", result.alphaInfo.rawValue)
    r.record("isMask", result.isMask)
    r.record("hasColorSpace", result.colorSpace != nil)
    r.record("sameColorSpace", result.colorSpace == source.colorSpace)
    if let data = result.dataProvider?.data {
        r.record("providerBytes", Array(data as Data))
    }
}
