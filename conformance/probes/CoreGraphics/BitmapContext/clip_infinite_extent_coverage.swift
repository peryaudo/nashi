// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_coverage(_ r: Recorder) {
    let size = 16
    let cases: [(String, CGFloat, CGFloat, CGFloat, CGAffineTransform)] = [
        ("inside", 4, 4, 5, .identity),
        ("shift_unbounded_axis", 7, 4, 5, .identity),
        ("shift_finite_axis", 4, 8, 5, .identity),
        ("narrow", 4, 4, 3, .identity),
        ("wide", 4, 4, 8, .identity),
        ("outside_unbounded_axis", -3, 3, 8, .identity),
        ("outside_finite_axis", 6, -2, 6, .identity),
        ("fractional", 3.25, 4.5, 4.25, .identity),
        ("translated", 4, 4, 5, CGAffineTransform(translationX: 3, y: 2)),
        ("scaled", 4, 4, 5, CGAffineTransform(scaleX: 1.5, y: 0.75)),
        ("rotated", 4, 4, 5, CGAffineTransform(rotationAngle: .pi / 6).concatenating(CGAffineTransform(translationX: 8, y: 3))),
        ("sheared", 4, 4, 5, CGAffineTransform(a: 1, b: 0.25, c: 0.5, d: 1, tx: 2, ty: 1)),
        ("reflected", 4, 4, 5, CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 12, ty: 0))
    ]

    for infiniteWidth in [true, false] {
        for (name, origin, offset, extent, transform) in cases {
            let rect = infiniteWidth
                ? CGRect(x: origin, y: offset, width: CGFloat.infinity, height: extent)
                : CGRect(x: offset, y: origin, width: extent, height: CGFloat.infinity)
            for construction in ["context", "immutable", "mutable"] {
                let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let key = "\(infiniteWidth ? "width" : "height")_\(name)_\(construction)"
                func recordBounds(_ stage: String) {
                    let bounds = c.boundingBoxOfClipPath
                    r.record("\(key)_\(stage)_null", bounds.isNull)
                    r.record("\(key)_\(stage)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
                }

                c.concatenate(transform)
                if construction == "context" {
                    c.addRect(rect)
                } else if construction == "immutable" {
                    c.addPath(CGPath(rect: rect, transform: nil))
                } else {
                    let path = CGMutablePath()
                    path.addRect(rect)
                    c.addPath(path)
                }
                r.record("\(key)_empty_before_clip", c.isPathEmpty)
                c.clip()
                recordBounds("transformed")

                // Return to device coordinates while retaining the clip.
                c.concatenate(c.ctm.inverted())
                recordBounds("device")
                c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                c.fill(CGRect(x: -16, y: -16, width: 48, height: 48))
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                let coverage = (0..<size).map { row in
                    (0..<size).map { x in
                        Int(bytes[row * c.bytesPerRow + x * 4 + 3])
                    }
                }
                r.record("\(key)_coverage", coverage)
                withExtendedLifetime(c) {}
            }
        }
    }
}
