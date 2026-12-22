// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animation_change_highlighted_array(_ r: Recorder) {
    func make(_ w: Int, _ h: Int, scale: CGFloat = 1, interpolate: Bool = false,
              _ color: (Int, Int) -> [UInt8]) -> UIImage {
        var bytes: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w { bytes += color(x, y) }
        }
        let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: interpolate, intent: .defaultIntent)!
        return UIImage(cgImage: cg, scale: scale, orientation: .up)
    }
    let a = make(8, 8) { _, _ in [255, 0, 0, 255] }
    let b = make(8, 8) { _, _ in [0, 255, 0, 255] }
    let c = make(8, 8) { _, _ in [0, 0, 255, 255] }
    for highlighted in [false, true] {
        let changes: [(String, [UIImage]?)] = [("other", [c, b]), ("empty", []), ("nil", nil)]
        for (name, images) in changes {
            let v = UIImageView(image: a)
            v.animationImages = [a, b]
            v.highlightedAnimationImages = [b, c]
            v.isHighlighted = highlighted
            v.startAnimating()
            let key = name + "_" + String(highlighted)
            r.record(key + "_before", v.isAnimating)
            v.highlightedAnimationImages = images
            r.record(key + "_after", v.isAnimating)
            v.stopAnimating()
        }
    }
}
