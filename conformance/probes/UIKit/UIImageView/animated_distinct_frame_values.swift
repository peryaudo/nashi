// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animated_distinct_frame_values(_ r: Recorder) {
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
    let a = bitmap(), t = bitmap("T")
    func imageRow(_ frames: [UIImage]?) -> [[String: Any]]? {
        frames?.map { frame in
            ["a": frame === a, "t": frame === t,
             "aPixels": frame.cgImage != nil && frame.cgImage === a.cgImage,
             "tPixels": frame.cgImage != nil && frame.cgImage === t.cgImage,
             "size": [Double(frame.size.width), Double(frame.size.height)]]
        }
    }
    func observe(_ label: String, _ v: UIImageView, _ image: UIImage) {
        r.record(label + "_animating", v.isAnimating)
        r.record(label + "_image", v.image === image)
        r.record(label + "_animationImages", imageRow(v.animationImages))
        r.record(label + "_highlightedAnimationImages", imageRow(v.highlightedAnimationImages))
        r.record(label + "_animationDuration", v.animationDuration)
        r.record(label + "_repeatCount", v.animationRepeatCount)
        r.record(label + "_sizes", sizes(v))
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 176, height: 112))
    window.isHidden = false
    defer { window.isHidden = true }
    for duration in [1.0, 0.0] {
        let key = String(duration)
        guard let image = UIImage.animatedImage(with: [a,t], duration: duration) else {
            r.record(key + "_nil", true)
            continue
        }
        r.record(key + "_images", imageRow(image.images))
        r.record(key + "_imageDuration", image.duration)
        let initialized = UIImageView(image: image)
        let assigned = UIImageView(frame: CGRect(x: 0, y: 0, width: 96, height: 80))
        assigned.image = image
        for (i, v) in [initialized, assigned].enumerated() {
            let label = key + "_" + String(i)
            observe(label + "_detached", v, image)
            window.addSubview(v)
            observe(label + "_shown", v, image)
            v.layoutIfNeeded()
            v.layer.displayIfNeeded()
            ProbeRunLoop.turn(1)
            observe(label + "_turn", v, image)
            v.stopAnimating()
            v.removeFromSuperview()
        }
    }
}
