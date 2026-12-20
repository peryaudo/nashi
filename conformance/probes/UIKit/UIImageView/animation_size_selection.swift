// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animation_size_selection(_ r: Recorder) {
    func bitmap(_ kind: String = "A", scale: CGFloat = 1, orientation: UIImage.Orientation = .up) -> UIImage {
        let w = kind == "H" ? 24 : kind == "B" ? 64 : kind == "F" ? 7 : 32
        let h = kind == "H" ? 40 : kind == "B" ? 32 : kind == "F" ? 5 : kind == "N" ? 32 : 16
        let colors: [[UInt8]] = [[255,0,0,255], [0,255,0,255], [0,0,255,255], [255,255,0,255],
                                 [0,255,255,255], [255,0,255,255], [102,102,102,255], [255,102,0,255]]
        var bytes: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w {
                let cell = kind == "B" ? 16 : 8
                let i = (y / cell) * 4 + x / cell
                if kind == "H" || kind == "N" {
                    let j = kind == "N" ? (y < 8 ? 0 : y < 24 ? 3 : 6) + (x < 8 ? 0 : x < 24 ? 1 : 2) : (y / 8) * 3 + x / 8
                    bytes += [UInt8(20 + j * 11), UInt8(230 - j * 9), UInt8(40 + j * 7), 255]
                } else if kind == "T" && y < 8 {
                    let alpha: UInt8 = [0,51,153,255][x / 8]
                    bytes += colors[i].prefix(3).map { UInt8(Int($0) * Int(alpha) / 255) } + [alpha]
                } else {
                    bytes += colors[i % 8]
                }
            }
        }
        let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg, scale: scale, orientation: orientation)
    }
    func sizes(_ v: UIImageView) -> [Double] {
        let i = v.intrinsicContentSize
        let f = v.sizeThatFits(CGSize(width: 10, height: 10))
        return [i.width, i.height, f.width, f.height, v.frame.width, v.frame.height].map { Double($0) }
    }
    let a = bitmap(), h = bitmap("H"), b = bitmap("B", scale: 1)
    let cases: [(UIImage?, UIImage?, [UIImage]?, [UIImage]?)] = [
        (nil, nil, [a,h], nil), (nil, nil, [h,a], nil),
        (nil, nil, nil, [a,h]), (nil, nil, nil, [h,a]),
        (nil, nil, [a,h], [b]), (nil, nil, [], [b]),
        (nil, nil, [a,h], []), (nil, nil, [], []),
        (a, h, [], []), (a, h, [h,b], [b,a])
    ]
    for (i, entry) in cases.enumerated() {
        for flag in [false, true] {
            let v = UIImageView(image: entry.0, highlightedImage: entry.1)
            v.animationImages = entry.2
            v.highlightedAnimationImages = entry.3
            v.isHighlighted = flag
            v.animationDuration = 2
            let key = String(i) + "_" + String(flag)
            r.record(key + "_idle", sizes(v))
            v.startAnimating()
            r.record(key + "_started", sizes(v))
            v.stopAnimating()
            r.record(key + "_stopped", sizes(v))
        }
    }
}
