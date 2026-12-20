// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_crop_provider_data_slice(_ r: Recorder) {
    let buffer = Data((0..<56).map { UInt8($0) })
    let slice = buffer[10..<46]
    let provider = CGDataProvider(data: slice as CFData)!
    let source = CGImage(width: 3, height: 3, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 12, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    let image = source?.cropping(to: CGRect(x: 1, y: 1, width: 2, height: 2))
    r.record("exists", image != nil)
    r.record("bytes", image?.dataProvider?.data.map { Array($0 as Data) })
}
