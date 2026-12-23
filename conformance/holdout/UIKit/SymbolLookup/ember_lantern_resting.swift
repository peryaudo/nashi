// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_ember_lantern_resting(_ r: Recorder) {
    let bytes = [UInt8](repeating: 128, count: 5 * 9 * 4)
    let cg = CGImage(width: 5, height: 9, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 20,
                     space: CGColorSpace(name: CGColorSpace.sRGB)!,
                     bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                     provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                     shouldInterpolate: false, intent: .defaultIntent)!
    let image = UIImage(cgImage: cg)
    r.record("values", [image.isSymbolImage, image.symbolConfiguration == nil])
    let applied = image.applyingSymbolConfiguration(UIImage.SymbolConfiguration(weight: .bold))
    r.record("applied", [applied != nil, applied === image, applied == image])
}
