// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_boundary_height_32(_ r: Recorder) {
    let size = 48
    let extent: CGFloat = 32
    let deltas: [CGFloat] = [-0.125, -0.0625, 0, 0.0625, 0.125]
    let origins: [(CGFloat, CGFloat)] = [(0, 0), (6, 0), (0, 3), (6, 3), (12, 9)]
    for scaled in [false, true] {
        let sx: CGFloat = scaled ? 1.5 : 1
        let sy: CGFloat = scaled ? 0.75 : 1
        let transform = CGAffineTransform(scaleX: sx, y: sy)
        let offset: CGFloat = scaled ? 4 : 8
        // The fractional controls use the unshifted prior clip. The integral
        // controls translate the rectangle and the prior clip together.
        var cases = origins.map { ($0.0, $0.1, CGFloat(0), CGFloat(0)) }
        if scaled {
            cases.append((0, 0, 0, -0.75))
            cases.append((0, 0, 0, 0.25))
            cases.append((0, 0, 0.25, 0))
        }
        for (dx, dy, shiftX, shiftY) in cases {
            let prior = CGRect(x: dx, y: dy, width: extent, height: extent)
            let x = offset + dx / sx + shiftX
            let y = 4 + dy / sy + shiftY
            let rect = CGRect(x: x, y: y, width: 5, height: CGFloat.infinity)
            let first = CGPoint(x: x, y: y).applying(transform)
            let second = CGPoint(x: x + 5, y: y).applying(transform)
            let prefix = "\(scaled ? "scale" : "identity")_\(dx)_\(dy)_\(shiftX)_\(shiftY)"

            func observe(_ key: String, add: (CGContext) -> Void) {
                let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                c.clip(to: prior)
                add(c)
                c.clip()
                c.concatenate(c.ctm.inverted())
                c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                c.fill(CGRect(x: 0, y: 0, width: size, height: size))
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                // Lossless whole-bitmap coverage: nonzero constant-alpha runs
                // [column, length, alpha] for each memory row.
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
            for firstDelta in deltas {
                for secondDelta in deltas {
                    let farFirst = CGPoint(x: prior.minX, y: first.y + (first.x - prior.minX) + firstDelta)
                    let farSecond = CGPoint(x: prior.minX, y: second.y + (second.x - prior.minX) + secondDelta)
                    observe("\(firstDelta)_\(secondDelta)") { c in
                        c.move(to: first)
                        c.addLine(to: second)
                        c.addLine(to: farSecond)
                        c.addLine(to: farFirst)
                        c.closePath()
                    }
                }
            }
        }
    }
}
