// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_acorn_forest_floor(_ r: Recorder) {
    let provider = CGDataProvider(data: Data([UInt8(7), 12, 23, 44]) as CFData)!
    func make() -> CGImage {
        CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
    let image = make()
    let others = [image, make(), image.copy(), image.copy(colorSpace: image.colorSpace!), image.cropping(to: CGRect(x: 0, y: 0, width: 1, height: 1))]
    r.record("equal", others.map { $0 == image })
    r.record("identical", others.map { $0 === image })
    r.record("hashEqual", others.map { $0?.hashValue == image.hashValue })
}
