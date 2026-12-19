// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_degenerate_rectangles(_ r: Recorder) {
    let cases: [(String, CGRect)] = [
        ("zero_width", CGRect(x: 24, y: 20, width: 0, height: 16)),
        ("zero_height", CGRect(x: 24, y: 20, width: 16, height: 0)),
        ("zero_both", CGRect(x: 24, y: 20, width: 0, height: 0)),
        ("disjoint", CGRect(x: 50, y: 50, width: 8, height: 8)),
        ("null", CGRect.null)
    ]
    for restricted in [false, true] {
        for direct in [false, true] {
            for (name, rect) in cases {
                let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let key = "\(restricted ? "restricted" : "fresh")_\(direct ? "rectangle" : "path")_\(name)"
                if restricted {
                    c.clip(to: CGRect(x: 12, y: 12, width: 36, height: 36))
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
                c.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                r.record("\(key)_pixels", [(8, 8), (32, 32), (54, 9), (55, 55)].map { x, row in
                    (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
                })
                withExtendedLifetime(c) {}
            }
        }
    }
}
