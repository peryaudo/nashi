// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_provider_mutable_true(_ r: Recorder) {
    let source = NSMutableData(data: Data([UInt8(1), 2, 3, 4]))
    let provider = CGDataProvider(data: source as CFData)!
    let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    r.record("before", image.dataProvider?.data.map { Array($0 as Data) })
    source.mutableBytes.assumingMemoryBound(to: UInt8.self)[0] = 99
    r.record("after", image.dataProvider?.data.map { Array($0 as Data) })
}
