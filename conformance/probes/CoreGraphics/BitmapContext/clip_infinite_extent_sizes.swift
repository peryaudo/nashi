// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_sizes(_ r: Recorder) {
    let cases: [(String, CGRect, CGAffineTransform, Bool)] = [
        ("inside", CGRect(x: 4, y: 4, width: CGFloat.infinity, height: 5), .identity, false),
        ("shift_finite_axis", CGRect(x: 4, y: 8, width: CGFloat.infinity, height: 5), .identity, false),
        ("scaled", CGRect(x: 4, y: 4, width: CGFloat.infinity, height: 5), CGAffineTransform(scaleX: 1.5, y: 0.75), false),
        ("translated_mutable", CGRect(x: 4, y: 4, width: CGFloat.infinity, height: 5), CGAffineTransform(translationX: 3, y: 2), true),
        ("height_shift_finite_axis", CGRect(x: 8, y: 4, width: 5, height: CGFloat.infinity), .identity, false),
        ("height_scaled", CGRect(x: 4, y: 4, width: 5, height: CGFloat.infinity), CGAffineTransform(scaleX: 1.5, y: 0.75), false),
        ("high_corner", CGRect(x: 4, y: 220, width: CGFloat.infinity, height: 5), .identity, false),
        ("high_corner_mutable", CGRect(x: 220, y: 220, width: CGFloat.infinity, height: 5), CGAffineTransform(translationX: 3, y: 2), true)
    ]
    for size in [32, 64, 256] {
        for (name, rect, transform, mutable) in cases {
            let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let key = "\(size)_\(name)"
            c.concatenate(transform)
            if mutable {
                let path = CGMutablePath()
                path.addRect(rect)
                c.addPath(path)
            } else {
                c.addRect(rect)
            }
            c.clip()
            c.concatenate(c.ctm.inverted())
            let bounds = c.boundingBoxOfClipPath
            r.record("\(key)_null", bounds.isNull)
            r.record("\(key)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
            c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
            c.fill(CGRect(x: -2, y: -2, width: size + 4, height: size + 4))

            // Each row stores every nonzero constant-alpha run as [start, length, alpha].
            // Unlisted columns have zero coverage, so the encoding is lossless.
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            var rows: [[[Int]]] = []
            for row in 0..<size {
                var runs: [[Int]] = []
                var start = 0
                var alpha = Int(bytes[row * c.bytesPerRow + 3])
                for x in 1...size {
                    let next = x == size ? 0 : Int(bytes[row * c.bytesPerRow + x * 4 + 3])
                    if next != alpha {
                        if alpha != 0 {
                            runs.append([start, x - start, alpha])
                        }
                        start = x
                        alpha = next
                    }
                }
                rows.append(runs)
            }
            r.record("\(key)_coverage", rows)
            withExtendedLifetime(c) {}
        }
    }
}
