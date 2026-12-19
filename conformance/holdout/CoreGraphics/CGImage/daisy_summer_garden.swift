// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_daisy_summer_garden(_ r: Recorder) {
    var decode: [CGFloat] = [0.1, 0.9, 0.2, 0.6, 0.4, 0.8]
    let provider = CGDataProvider(data: Data([UInt8(1), 2, 3, 4]) as CFData)!
    let image = decode.withUnsafeBufferPointer { buffer in
        CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: buffer.baseAddress, shouldInterpolate: false, intent: .defaultIntent)
    }
    r.record("exists", image != nil)
    r.record("before", image?.decode.map { UnsafeBufferPointer(start: $0, count: 6).map { Double($0) } })
    decode[0] = 0.6
    r.record("after", image?.decode.map { UnsafeBufferPointer(start: $0, count: 6).map { Double($0) } })
}
