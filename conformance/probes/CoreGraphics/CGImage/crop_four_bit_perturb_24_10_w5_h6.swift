// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_crop_four_bit_perturb_24_10_w5_h6(_ r: Recorder) {
    let byteCount = 240
    var strides: [Int] = []
    var counts: [Int] = []
    var returnedBytes: [[UInt8]] = []
    // Offset -1 is the all-zero baseline; each other offset changes exactly one byte.
    for offset in -1..<byteCount {
        autoreleasepool {
            var sourceBytes = Data(repeating: 0, count: byteCount)
            if offset >= 0 {
                sourceBytes[offset] = 255
            }
            let provider = CGDataProvider(data: sourceBytes as CFData)!
            let source = CGImage(width: 13, height: 24, bitsPerComponent: 4, bitsPerPixel: 4, bytesPerRow: 10, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
            let image = source?.cropping(to: CGRect(x: 1, y: 0, width: 5, height: 6))
            let bytes = image?.dataProvider?.data.map { Array($0 as Data) }
            strides.append(image?.bytesPerRow ?? -1)
            counts.append(bytes?.count ?? -1)
            returnedBytes.append(bytes ?? [])
        }
    }
    r.record("offsets", Array(-1..<byteCount))
    r.record("strides", strides)
    r.record("counts", counts)
    r.record("bytes", returnedBytes)
}
