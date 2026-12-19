// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_decode_gray(_ r: Recorder) {
    let provider = CGDataProvider(data: Data([UInt8(19), 57]) as CFData)!
    let decode: [CGFloat] = [0.8, 0.2]
    let image = decode.withUnsafeBufferPointer { buffer in
        CGImage(width: 2, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 2, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: buffer.baseAddress, shouldInterpolate: true, intent: .defaultIntent)
    }
    r.record("exists", image != nil)
    r.record("decode", image?.decode.map { UnsafeBufferPointer(start: $0, count: 2).map { Double($0) } })
}
