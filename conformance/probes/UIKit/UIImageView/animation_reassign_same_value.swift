// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animation_reassign_same_value(_ r: Recorder) {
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
    let frames = [a, b]
    let changes: [(String, (UIImageView) -> Void)] = [
        ("duration", { $0.animationDuration = 2 }),
        ("repeat", { $0.animationRepeatCount = 3 }),
        ("images", { $0.animationImages = frames }),
        ("highlightedImages", { $0.highlightedAnimationImages = nil }),
        ("highlighted", { $0.isHighlighted = false })
    ]
    for (key, change) in changes {
        let v = UIImageView(image: a)
        v.animationImages = frames
        v.animationDuration = 2
        v.animationRepeatCount = 3
        v.startAnimating()
        r.record(key + "_before", v.isAnimating)
        change(v)
        r.record(key + "_after", v.isAnimating)
        v.stopAnimating()
    }
}
