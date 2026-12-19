// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_corner_sweep(_ r: Recorder) {
    let size = 32
    let cases: [(String, CGFloat, CGAffineTransform)] = [
        ("identity", 8, .identity),
        ("scaled", 4, CGAffineTransform(scaleX: 1.5, y: 0.75))
    ]
    for (name, originY, transform) in cases {
        for axis in ["x", "y"] {
            for step in -4...4 {
                let delta = CGFloat(step) / 4
                let x = 4 + (axis == "x" ? delta : 0)
                let y = originY + (axis == "y" ? delta : 0)
                let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let key = "\(name)_\(axis)_\(step)"
                c.concatenate(transform)
                c.addRect(CGRect(x: x, y: y, width: CGFloat.infinity, height: 5))
                c.clip()
                c.concatenate(c.ctm.inverted())
                let bounds = c.boundingBoxOfClipPath
                r.record("\(key)_null", bounds.isNull)
                r.record("\(key)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
                c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                c.fill(CGRect(x: -2, y: -2, width: size + 4, height: size + 4))
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                var rows: [[[Int]]] = []
                for row in 0..<size {
                    var runs: [[Int]] = []
                    var start = 0
                    var alpha = Int(bytes[row * c.bytesPerRow + 3])
                    for column in 1...size {
                        let next = column == size ? 0 : Int(bytes[row * c.bytesPerRow + column * 4 + 3])
                        if next != alpha {
                            if alpha != 0 {
                                runs.append([start, column - start, alpha])
                            }
                            start = column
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
}
