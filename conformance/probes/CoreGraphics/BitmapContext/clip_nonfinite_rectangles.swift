// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_nonfinite_rectangles(_ r: Recorder) {
    var cases: [(String, CGRect)] = []
    let values: [(String, CGFloat)] = [
        ("nan", .nan), ("positive_infinity", .infinity), ("negative_infinity", -.infinity)
    ]
    for (name, value) in values {
        cases.append(("\(name)_x", CGRect(x: value, y: 20, width: 24, height: 24)))
        cases.append(("\(name)_y", CGRect(x: 20, y: value, width: 24, height: 24)))
        cases.append(("\(name)_width", CGRect(x: 20, y: 20, width: value, height: 24)))
        cases.append(("\(name)_height", CGRect(x: 20, y: 20, width: 24, height: value)))
    }
    cases.append(("infinite_rectangle", .infinite))
    cases.append(("infinite_width_outside", CGRect(x: 72, y: 20, width: CGFloat.infinity, height: 24)))
    cases.append(("infinite_height_outside", CGRect(x: 20, y: 72, width: 24, height: CGFloat.infinity)))

    let full = CGRect(x: 0, y: 0, width: 64, height: 64)
    let prior = CGRect(x: 12, y: 12, width: 40, height: 40)
    for restricted in [false, true] {
        for direct in [false, true] {
            for (name, rect) in cases {
                let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let key = "\(restricted ? "restricted" : "fresh")_\(direct ? "rectangle" : "path")_\(name)"
                if restricted {
                    c.clip(to: prior)
                }
                if direct {
                    c.clip(to: rect)
                } else {
                    c.addRect(rect)
                    r.record("\(key)_empty_before_clip", c.isPathEmpty)
                    c.clip()
                }

                let bounds = c.boundingBoxOfClipPath
                r.record("\(key)_null", bounds.isNull)
                r.record("\(key)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
                r.record("\(key)_empty_after_clip", c.isPathEmpty)
                c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
                c.fill(full)
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                r.record("\(key)_pixels", [(8, 8), (16, 32), (32, 47), (32, 32),
                                          (48, 32), (32, 15), (48, 15), (56, 55)].map { x, row in
                    (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
                })
                withExtendedLifetime(c) {}
            }
        }
    }
}
