// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_shared_height(_ r: Recorder) {
    let size = 48
    let cases: [(String, Bool, CGFloat, CGFloat, CGFloat)] = [
        ("identity", false, 0, 0, 0),
        ("translated", false, 6, 3, 0),
        ("scale", true, 0, 0, 0),
        ("scale_translated", true, 0, 3, 0),
        ("scale_fractional", true, 0, 0, -0.75)
    ]
    for extent in [CGFloat(16), 32] {
        for (name, scaled, dx, dy, shiftY) in cases {
            let sx: CGFloat = scaled ? 1.5 : 1
            let sy: CGFloat = scaled ? 0.75 : 1
            let transform = CGAffineTransform(scaleX: sx, y: sy)
            let offset: CGFloat = scaled ? 4 : 8
            let prior = CGRect(x: dx, y: dy, width: extent, height: extent)
            let x = offset + dx / sx
            let y = 4 + dy / sy + shiftY
            let rect = CGRect(x: x, y: y, width: 5, height: CGFloat.infinity)
            let first = CGPoint(x: x, y: y).applying(transform)
            let second = CGPoint(x: x + 5, y: y).applying(transform)
            let prefix = "\(extent)_\(name)"

            func observe(_ key: String, add: (CGContext) -> Void) {
                let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                c.clip(to: prior)
                add(c)
                c.clip()
                c.concatenate(c.ctm.inverted())
                c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                c.fill(CGRect(x: 0, y: 0, width: size, height: size))
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                // Every memory row contains all nonzero constant-alpha runs.
                var rows: [[[Int]]] = []
                for row in 0..<size {
                    var runs: [[Int]] = []
                    var start = 0
                    var alpha = Int(bytes[row * c.bytesPerRow + 3])
                    for column in 1...size {
                        let next = column == size ? 0 : Int(bytes[row * c.bytesPerRow + column * 4 + 3])
                        if next != alpha {
                            if alpha != 0 { runs.append([start, column - start, alpha]) }
                            start = column
                            alpha = next
                        }
                    }
                    rows.append(runs)
                }
                r.record(prefix + "_" + key, rows)
                withExtendedLifetime(c) {}
            }
            observe("infinite") { c in
                c.concatenate(transform)
                c.addRect(rect)
            }
            for exponent in 16...24 {
                let magnitude = CGFloat(1 << exponent)
                let shared = CGPoint(x: -magnitude, y: magnitude)
                observe("\(exponent)_shared") { c in
                    c.move(to: first)
                    c.addLine(to: second)
                    c.addLine(to: shared)
                    c.closePath()
                }
            }
        }
    }
}
