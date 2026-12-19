// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_ClipMasks_key_metadata(_ r: Recorder) {
    let candidate_source = CGImage(width: 4, height: 3, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data([125, 65, 10, 255, 100, 65, 10, 255, 150, 65, 10, 255, 125, 50, 10, 255, 125, 80, 10, 255, 125, 65, 0, 255, 125, 65, 20, 255, 99, 65, 10, 255, 151, 65, 10, 255, 125, 49, 10, 255, 125, 81, 10, 255, 125, 65, 21, 255]) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", candidate_source != nil)
    guard let source = candidate_source else { return }
    let candidate_result = source.copy(maskingColorComponents: [100, 150, 50, 80, 0, 20])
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
