// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
#if canImport(Darwin)
import CoreFoundation
#endif
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animated_image_in_window(_ r: Recorder) {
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
    func layerRow(_ v: UIImageView, _ image: UIImage?) -> [String: Any] {
        let l = v.layer
        #if !canImport(Darwin)
        let cg = l.contents as? CGImage
        #else
        let cg: CGImage?
        if let contents = l.contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID {
            cg = (contents as! CGImage)
        } else {
            cg = nil
        }
        #endif
        return ["kind": l.contents == nil ? "nil" : cg != nil ? "CGImage" : l.contents is UIImage ? "UIImage" : "other",
                "pixels": cg.map { [$0.width, $0.height] } ?? [], "same": cg != nil && cg === image?.cgImage,
                "gravity": l.contentsGravity.rawValue, "scale": Double(l.contentsScale),
                "rect": [l.contentsRect.origin.x, l.contentsRect.origin.y, l.contentsRect.width, l.contentsRect.height].map { Double($0) },
                "center": [l.contentsCenter.origin.x, l.contentsCenter.origin.y, l.contentsCenter.width, l.contentsCenter.height].map { Double($0) },
                "opaque": l.isOpaque, "masks": l.masksToBounds, "redraw": l.needsDisplayOnBoundsChange,
                "subviews": v.subviews.count, "sublayers": l.sublayers?.count ?? 0]
    }
    func observe(_ key: String, _ v: UIImageView, _ image: UIImage, _ frame: UIImage) {
        r.record(key + "_animating", v.isAnimating)
        r.record(key + "_image", v.image === image)
        r.record(key + "_array", v.animationImages?.map { $0 === frame })
        r.record(key + "_duration", v.animationDuration)
        r.record(key + "_layer", layerRow(v, image))
        #if !canImport(Darwin)
        let shown = v.layer.contents as? CGImage
        r.record(key + "_frameIdentity", shown != nil && shown === frame.cgImage)
        #else
        let cg = v.layer.contents
        if let cg, CFGetTypeID(cg as CFTypeRef) == CGImage.typeID {
            r.record(key + "_frameIdentity", (cg as! CGImage) === frame.cgImage)
        } else {
            r.record(key + "_frameIdentity", false)
        }
        #endif
    }
    let a = bitmap()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 176, height: 112))
    window.isHidden = false
    defer { window.isHidden = true }
    for duration in [1.0, 0.0] {
        let key = String(duration)
        guard let image = UIImage.animatedImage(with: [a, a], duration: duration) else {
            r.record(key + "_nil", true)
            continue
        }
        let initialized = UIImageView(image: image)
        initialized.frame = CGRect(x: 10, y: 10, width: 96, height: 80)
        window.addSubview(initialized)
        observe(key + "_init_immediate", initialized, image, a)
        initialized.layoutIfNeeded()
        initialized.layer.displayIfNeeded()
        ProbeRunLoop.turn(1)
        observe(key + "_init_turn", initialized, image, a)
        initialized.stopAnimating()
        initialized.removeFromSuperview()

        let assigned = UIImageView(frame: CGRect(x: 10, y: 10, width: 96, height: 80))
        window.addSubview(assigned)
        assigned.image = image
        observe(key + "_setter_immediate", assigned, image, a)
        assigned.layoutIfNeeded()
        assigned.layer.displayIfNeeded()
        ProbeRunLoop.turn(1)
        observe(key + "_setter_turn", assigned, image, a)
        assigned.stopAnimating()
        assigned.removeFromSuperview()
    }
}
