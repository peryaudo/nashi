// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_scarlet_thistle_lagoon(_ r: Recorder) {
    func bitmap(_ w: Int = 40, _ h: Int = 24, _ translucent: Bool = false) -> CGImage {
        let colors: [[UInt8]] = [[210, 60, 20, 255], [30, 180, 90, 255], [40, 70, 220, 255],
                                 translucent ? [90, 50, 10, 128] : [180, 100, 20, 255]]
        var bytes = [UInt8]()
        for y in 0..<h {
            for x in 0..<w { bytes += colors[(y < h/2 ? 0 : 2) + (x < w/2 ? 0 : 1)] }
        }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let cg = bitmap(48,32)
    let original = UIImage(cgImage: cg)
    let copies = [original,UIImage(cgImage: cg),UIImage(cgImage: bitmap(48,32)),UIImage(cgImage: cg.copy()!),UIImage(cgImage: original.cgImage!)]
    for (i,copy) in copies.enumerated() { r.record("pair_\(i)", [original == copy,original.hash == copy.hash,original === copy]) }
    let empty = UIImage(), other = UIImage()
    r.record("empty", [empty == other,empty.hash == other.hash])
    r.record("other", [original.isEqual(nil),original.isEqual("image"),original.isEqual(cg)])
}
