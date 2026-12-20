// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_window_animation_array_states(_ r: Recorder) {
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
    let a = bitmap(), h = bitmap("H")
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 176, height: 112))
    window.isHidden = false
    defer { window.isHidden = true }
    let cases: [([UIImage]?, [UIImage]?, Bool)] = [
        ([a,h], nil, false), ([a], nil, false), ([], nil, false), (nil, nil, false),
        (nil, [a,h], false), (nil, [a,h], true), (nil, [a], true), (nil, [], true),
        ([a,h], [], true), ([a,h], [h,a], true)
    ]
    for (i, entry) in cases.enumerated() {
        let v = UIImageView(image: entry.0 == nil && entry.1 != nil ? nil : a)
        v.frame = CGRect(x: 10, y: 10, width: 96, height: 80)
        window.addSubview(v)
        v.animationImages = entry.0
        v.highlightedAnimationImages = entry.1
        v.isHighlighted = entry.2
        v.animationDuration = 2
        let initial = v.isAnimating
        v.stopAnimating()
        let stoppedFirst = v.isAnimating
        v.startAnimating()
        let started = v.isAnimating
        ProbeRunLoop.turn(1)
        let afterTurn = v.isAnimating
        v.startAnimating()
        let startedAgain = v.isAnimating
        v.stopAnimating()
        let stopped = v.isAnimating
        ProbeRunLoop.turn(1)
        r.record("state_" + String(i), [initial, stoppedFirst, started, afterTurn, startedAgain, stopped, v.isAnimating])
        v.removeFromSuperview()
    }
}
