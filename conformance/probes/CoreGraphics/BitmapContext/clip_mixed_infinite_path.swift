// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_mixed_infinite_path(_ r: Recorder) {
    let size = 24
    let finite = CGRect(x: 2.375, y: 2.25, width: 10.5, height: 6.625)
    let unbounded = CGRect(x: 4, y: 4, width: CGFloat.infinity, height: 5)
    for (name, rule) in [("winding", CGPathFillRule.winding), ("even_odd", CGPathFillRule.evenOdd)] {
        for contents in ["finite", "unbounded", "both"] {
            let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            if contents != "unbounded" {
                c.addRect(finite)
            }
            if contents != "finite" {
                c.addRect(unbounded)
            }
            c.clip(using: rule)
            let key = "\(name)_\(contents)"
            let bounds = c.boundingBoxOfClipPath
            r.record("\(key)_null", bounds.isNull)
            r.record("\(key)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
            c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: size, height: size))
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
