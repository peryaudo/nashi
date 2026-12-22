// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animated_scale_replaces_still_scale(_ r: Recorder) {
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
    let cases: [(String, CGFloat, CGFloat, CGFloat)] = [
        ("twoTwoTwo", 2, 2, 2), ("twoTwoOne", 2, 2, 1), ("oneTwoTwo", 1, 2, 2),
        ("threeTwoThree", 3, 2, 3), ("twoOneTwo", 2, 1, 2)
    ]
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
    window.isHidden = false
    defer { window.isHidden = true }
    for (name, priorScale, frameScale, nextScale) in cases {
        let prior = make(12, 12, scale: priorScale) { _, _ in [255, 0, 0, 255] }
        let first = make(12, 12, scale: frameScale) { _, _ in [0, 255, 0, 255] }
        let second = make(12, 12, scale: frameScale) { _, _ in [0, 0, 255, 255] }
        let next = make(12, 12, scale: nextScale) { _, _ in [255, 255, 0, 255] }
        guard let animated = UIImage.animatedImage(with: [first, second], duration: 0.5) else {
            r.record(name + "_nil", true)
            continue
        }
        for shown in [false, true] {
            let v = UIImageView(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
            if shown { window.addSubview(v) }
            let key = name + (shown ? "_shown" : "_detached")
            for (step, image) in [("prior", prior), ("animated", animated), ("next", next)] {
                v.image = image
                r.record(key + "_" + step, Double(v.layer.contentsScale))
                ProbeRunLoop.turn(1)
                r.record(key + "_" + step + "_turn", Double(v.layer.contentsScale))
            }
            v.stopAnimating()
            v.removeFromSuperview()
        }
    }
}
