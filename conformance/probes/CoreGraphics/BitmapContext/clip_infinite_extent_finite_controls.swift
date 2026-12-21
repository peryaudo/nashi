// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_finite_controls(_ r: Recorder) {
    let corners: [(String, CGFloat, CGFloat)] = [
        ("integral", 0, 0), ("shift_x", 0.25, 0), ("shift_y", 0, -0.75)
    ]
    // Perturb the two far endpoints independently, then test a parallel shift.
    let endpoints: [(String, CGFloat, CGFloat)] = [
        ("parallel", 0, 0), ("first_minus", -0.5, 0), ("first_plus", 0.5, 0),
        ("second_minus", 0, -0.5), ("second_plus", 0, 0.5), ("both_plus", 0.5, 0.5)
    ]
    let transforms: [(String, CGAffineTransform)] = [
        ("identity", .identity), ("scale", CGAffineTransform(scaleX: 1.5, y: 0.75))
    ]
    for infiniteWidth in [true, false] {
        for (name, transform) in transforms {
            let size = name == "identity" ? 16 : 32
            for (corner, dx, dy) in corners {
                let offset: CGFloat = name == "identity" ? 8 : 4
                let x = (infiniteWidth ? 4 : offset) + dx
                let y = (infiniteWidth ? offset : 4) + dy
                let rect = infiniteWidth
                    ? CGRect(x: x, y: y, width: CGFloat.infinity, height: 5)
                    : CGRect(x: x, y: y, width: 5, height: CGFloat.infinity)
                let first = CGPoint(x: x, y: y).applying(transform)
                let second = CGPoint(x: infiniteWidth ? x : x + 5, y: infiniteWidth ? y + 5 : y).applying(transform)
                let prefix = "\(infiniteWidth ? "width" : "height")_\(name)_\(corner)"

                func observe(_ key: String, add: (CGContext) -> Void) {
                    let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    add(c)
                    c.clip()
                    c.concatenate(c.ctm.inverted())
                    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                    c.fill(CGRect(x: 0, y: 0, width: size, height: size))
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    let coverage = (0..<size).map { row in
                        (0..<size).map { column in
                            Int(bytes[row * c.bytesPerRow + column * 4 + 3])
                        }
                    }
                    r.record(prefix + "_" + key, coverage)
                    withExtendedLifetime(c) {}
                }
                observe("infinite") { c in
                    c.concatenate(transform)
                    c.addRect(rect)
                }
                for distance in [CGFloat(24), 48] {
                    for (variant, firstShift, secondShift) in endpoints {
                        // Extend the finite edge along the diagonal observed in the
                        // existing identity coverage maps. Offsets are in device space.
                        let sign: CGFloat = infiniteWidth ? 1 : -1
                        let farFirst = CGPoint(x: first.x + sign * distance, y: first.y - sign * distance + firstShift)
                        let farSecond = CGPoint(x: second.x + sign * distance, y: second.y - sign * distance + secondShift)
                        observe("\(distance)_\(variant)") { c in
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
}
