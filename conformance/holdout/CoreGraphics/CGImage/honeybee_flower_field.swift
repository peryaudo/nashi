// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_honeybee_flower_field(_ r: Recorder) {
    let data = Data([UInt8(7), 12, 23, 44]) as CFData
    let a = CGDataProvider(data: data)!
    let b = CGDataProvider(data: data)!
    let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: a, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    r.record("equal", [a == a, a == b, image.dataProvider == a, image.dataProvider == image.dataProvider])
    r.record("identical", [a === b, image.dataProvider === a, image.dataProvider === image.dataProvider])
    r.record("hashEqual", a.hashValue == b.hashValue)
}
