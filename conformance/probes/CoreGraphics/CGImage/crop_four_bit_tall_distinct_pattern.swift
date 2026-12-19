// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_crop_four_bit_tall_distinct_pattern(_ r: Recorder) {
    var sourceBytes = Data()
    for index in 0..<192 {
        let high = (index % 16) * 16
        let low = index / 16
        sourceBytes.append(UInt8(high + low))
    }
    let provider = CGDataProvider(data: sourceBytes as CFData)!
    let source = CGImage(width: 13, height: 24, bitsPerComponent: 4, bitsPerPixel: 4, bytesPerRow: 8, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    r.record("sourceExists", source != nil)
    let image = source?.cropping(to: CGRect(x: 1, y: 0, width: 5, height: 3))
    r.record("exists", image != nil)
    guard let image else { return }
    r.record("size", [image.width, image.height])
    r.record("layout", [image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow])
    let bytes = image.dataProvider?.data.map { Array($0 as Data) }
    r.record("count", bytes?.count)
    r.record("bytes", bytes)
}
