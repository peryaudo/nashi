// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_finite_repeat_window_entry(_ r: Recorder) {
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
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
    window.isHidden = false
    defer { window.isHidden = true }
    func prepared() -> UIImageView {
        let v = UIImageView(image: a)
        v.animationImages = [b, c]
        v.animationDuration = 0.2
        v.animationRepeatCount = 1
        return v
    }
    let entering = prepared()
    entering.startAnimating()
    r.record("entering_start", entering.isAnimating)
    window.addSubview(entering)
    r.record("entering_added", entering.isAnimating)
    let views = [("entering", entering)]
    ProbeRunLoop.run(for: 0.05)
    for (key, v) in views { r.record(key + "_early", v.isAnimating) }
    ProbeRunLoop.run(for: 0.55)
    for (key, v) in views { r.record(key + "_late", v.isAnimating) }
    for (_, v) in views {
        v.stopAnimating()
        v.removeFromSuperview()
    }
}
