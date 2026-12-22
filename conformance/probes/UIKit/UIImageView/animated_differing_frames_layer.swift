// SPDX-License-Identifier: Apache-2.0
import Foundation
#if canImport(Darwin)
import CoreFoundation
#endif
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animated_differing_frames_layer(_ r: Recorder) {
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
    let a = make(8, 4) { x, _ in x < 4 ? [255, 0, 0, 255] : [0, 255, 0, 255] }
    let other = make(8, 4) { _, _ in [0, 0, 255, 255] }
    let tall = make(6, 10) { _, _ in [255, 255, 0, 255] }
    let dense = make(16, 12, scale: 2) { _, _ in [0, 255, 255, 255] }
    let template = a.withRenderingMode(.alwaysTemplate)
    let original = other.withRenderingMode(.alwaysOriginal)
    func index(_ cg: CGImage?, _ frames: [UIImage]) -> Int {
        guard let cg else { return -1 }
        return frames.firstIndex { $0.cgImage === cg } ?? -2
    }
    let cases: [(String, [UIImage])] = [
        ("pixels", [a, other]), ("pixelsReversed", [other, a]), ("size", [a, tall]),
        ("sizeReversed", [tall, a]), ("scale", [dense, a]), ("scaleReversed", [a, dense]),
        ("mode", [template, original]), ("modeReversed", [original, template])
    ]
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
    window.isHidden = false
    defer { window.isHidden = true }
    for (key, frames) in cases {
        guard let image = UIImage.animatedImage(with: frames, duration: 0.5) else {
            r.record(key + "_nil", true)
            continue
        }
        let v = UIImageView(image: image)
        func row() -> [String: Any] {
            let contents = v.layer.contents
            var cg: CGImage?
            #if !canImport(Darwin)
            cg = contents as? CGImage
            #else
            if let contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID { cg = (contents as! CGImage) }
            #endif
            return ["empty": contents == nil, "frame": index(cg, frames),
                    "pixels": cg.map { [$0.width, $0.height] } ?? [],
                    "scale": Double(v.layer.contentsScale),
                    "size": [Double(v.intrinsicContentSize.width), Double(v.intrinsicContentSize.height)]]
        }
        r.record(key + "_detached", row())
        window.addSubview(v)
        v.layoutIfNeeded()
        ProbeRunLoop.turn(1)
        r.record(key + "_turn", row())
        v.stopAnimating()
        v.removeFromSuperview()
    }
}
