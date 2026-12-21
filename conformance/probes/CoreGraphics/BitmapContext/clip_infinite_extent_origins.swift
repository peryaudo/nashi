// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_origins(_ r: Recorder) {
    let size = 48
    let origins: [(CGFloat, CGFloat)] = [(0, 0), (6, 0), (0, 3), (6, 3), (12, 9)]
    for extent in [16, 32] {
        for infiniteWidth in [true, false] {
            for scaled in [false, true] {
                let sx: CGFloat = scaled ? 1.5 : 1
                let sy: CGFloat = scaled ? 0.75 : 1
                let offset: CGFloat = scaled ? 4 : 8
                for (dx, dy) in origins {
                    let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    c.clip(to: CGRect(x: dx, y: dy, width: CGFloat(extent), height: CGFloat(extent)))
                    c.scaleBy(x: sx, y: sy)
                    // Shift the user-space origin so that the device-space rectangle
                    // moves by exactly the same integer offset as the finite clip.
                    let x = (infiniteWidth ? 4 : offset) + dx / sx
                    let y = (infiniteWidth ? offset : 4) + dy / sy
                    let rect = infiniteWidth
                        ? CGRect(x: x, y: y, width: CGFloat.infinity, height: 5)
                        : CGRect(x: x, y: y, width: 5, height: CGFloat.infinity)
                    c.addRect(rect)
                    c.clip()
                    c.concatenate(c.ctm.inverted())
                    let key = "\(extent)_\(infiniteWidth ? "width" : "height")_\(scaled ? "scale" : "identity")_\(dx)_\(dy)"
                    let bounds = c.boundingBoxOfClipPath
                    r.record(key + "_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
                    c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                    c.fill(CGRect(x: 0, y: 0, width: size, height: size))
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    let coverage = (0..<size).map { row in
                        (0..<size).map { column in
                            Int(bytes[row * c.bytesPerRow + column * 4 + 3])
                        }
                    }
                    r.record(key + "_coverage", coverage)
                    withExtendedLifetime(c) {}
                }
            }
        }
    }
}
