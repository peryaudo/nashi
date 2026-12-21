// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_slopes_height(_ r: Recorder) {
    let size = 48
    let cases: [(String, Bool, CGFloat, CGFloat, CGFloat)] = [
        ("identity", false, 0, 0, 0),
        ("translated", false, 6, 3, 0),
        ("scale", true, 0, 0, 0),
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
            let first = CGPoint(x: x, y: y).applying(transform)
            let second = CGPoint(x: x + 5, y: y).applying(transform)
            let prefix = "\(extent)_\(name)"

            func observe(_ key: String, farFirst: CGPoint) {
                // The far edge is the translated near edge. Both long edges
                // therefore have the same geometric slope.
                let farSecond = CGPoint(x: farFirst.x + (second.x - first.x),
                                        y: farFirst.y + (second.y - first.y))
                let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                c.clip(to: prior)
                c.move(to: first)
                c.addLine(to: second)
                c.addLine(to: farSecond)
                c.addLine(to: farFirst)
                c.closePath()
                c.clip()
                c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                c.fill(CGRect(x: 0, y: 0, width: size, height: size))
                let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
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
            func shortEndpoint(slope: CGFloat) -> CGPoint {
                // A 64-point run extends beyond every prior clip without
                // requiring a distant vertex. Slope is rise per horizontal run.
                let distance: CGFloat = 64
                return CGPoint(x: first.x - distance, y: first.y + distance * slope)
            }
            observe("unit", farFirst: shortEndpoint(slope: 1))
            for k in 12...20 {
                let delta = 1 / CGFloat(1 << k)
                observe("minus_\(k)", farFirst: shortEndpoint(slope: 1 - delta))
                observe("plus_\(k)", farFirst: shortEndpoint(slope: 1 + delta))
            }
            for exponent in 16...24 {
                let magnitude = CGFloat(1 << exponent)
                let absolute = CGPoint(x: -magnitude, y: magnitude)
                let slope = (absolute.y - first.y) / (first.x - absolute.x)
                observe("absolute_\(exponent)", farFirst: absolute)
                observe("matched_\(exponent)", farFirst: shortEndpoint(slope: slope))
            }
        }
    }
}
