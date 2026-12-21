// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_prior_fractional(_ r: Recorder) {
    let size = 48
    func context(prior: CGRect) -> CGContext {
        let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.clip(to: prior)
        return c
    }
    func observe(_ c: CGContext, key: String) {
        let bounds = c.boundingBoxOfClipPath
        r.record(key + "_null", bounds.isNull)
        r.record(key + "_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
        c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        c.fill(CGRect(x: 0, y: 0, width: size, height: size))
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        let coverage = (0..<size).map { row in
            (0..<size).map { column in
                Int(bytes[row * c.bytesPerRow + column * 4 + 3])
            }
        }
        r.record(key + "_coverage", coverage)
        withExtendedLifetime(c) {}
    }
    for extent in [CGFloat(16), 32] {
        for fractional in [false, true] {
            let dx: CGFloat = fractional ? 0.25 : 0
            let dy: CGFloat = fractional ? 0.5 : 0
            let prior = CGRect(x: dx, y: dy, width: extent, height: extent)
            let prefix = "\(extent)_\(fractional ? "fractional" : "integral")"
            observe(context(prior: prior), key: prefix + "_prior_only")
            for infiniteWidth in [true, false] {
                for scaled in [false, true] {
                    let sx: CGFloat = scaled ? 1.5 : 1
                    let sy: CGFloat = scaled ? 0.75 : 1
                    let finiteAxis: CGFloat = scaled ? 4 : 8
                    // Keep the second path fixed as a control, then translate
                    // it by the same device displacement as the prior clip.
                    for shifted in (fractional ? [false, true] : [false]) {
                        let c = context(prior: prior)
                        let x = (infiniteWidth ? 4 : finiteAxis) + (shifted ? dx / sx : 0)
                        let y = (infiniteWidth ? finiteAxis : 4) + (shifted ? dy / sy : 0)
                        let rect = infiniteWidth
                            ? CGRect(x: x, y: y, width: CGFloat.infinity, height: 5)
                            : CGRect(x: x, y: y, width: 5, height: CGFloat.infinity)
                        c.scaleBy(x: sx, y: sy)
                        c.addRect(rect)
                        c.clip()
                        c.concatenate(c.ctm.inverted())
                        let key = prefix + "_\(infiniteWidth ? "width" : "height")_\(scaled ? "scale" : "identity")_\(shifted ? "shifted" : "fixed")"
                        observe(c, key: key)
                    }
                }
            }
        }
    }
}
