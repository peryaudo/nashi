// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_dimensions(_ r: Recorder) {
    for n in [16, 32, 64] {
        let dimensions = [(n - 1, n), (n, n - 1), (n, n), (n + 1, n), (n, n + 1)]
        for (width, height) in dimensions {
            for larger in [false, true] {
                let bitmapWidth = larger ? 72 : width
                let bitmapHeight = larger ? 72 : height
                for infiniteWidth in [true, false] {
                    for scaled in [false, true] {
                        let c = CGContext(data: nil, width: bitmapWidth, height: bitmapHeight, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                        if larger {
                            c.clip(to: CGRect(x: 0, y: 0, width: width, height: height))
                        }
                        let offset: CGFloat = scaled ? 4 : 8
                        let rect = infiniteWidth
                            ? CGRect(x: 4, y: offset, width: CGFloat.infinity, height: 5)
                            : CGRect(x: offset, y: 4, width: 5, height: CGFloat.infinity)
                        if scaled { c.scaleBy(x: 1.5, y: 0.75) }
                        c.addRect(rect)
                        c.clip()
                        c.concatenate(c.ctm.inverted())
                        c.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
                        c.fill(CGRect(x: 0, y: 0, width: bitmapWidth, height: bitmapHeight))
                        let key = "\(width)x\(height)_\(larger ? "restricted" : "fresh")_\(infiniteWidth ? "width" : "height")_\(scaled ? "scale" : "identity")"
                        let bounds = c.boundingBoxOfClipPath
                        r.record(key + "_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
                        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                        // Store every nonzero constant-alpha run as [column, length, alpha],
                        // with rows ordered from the first bitmap memory row.
                        var rows: [[[Int]]] = []
                        for row in 0..<bitmapHeight {
                            var runs: [[Int]] = []
                            var start = 0
                            var alpha = Int(bytes[row * c.bytesPerRow + 3])
                            for column in 1...bitmapWidth {
                                let next = column == bitmapWidth ? 0 : Int(bytes[row * c.bytesPerRow + column * 4 + 3])
                                if next != alpha {
                                    if alpha != 0 { runs.append([start, column - start, alpha]) }
                                    start = column
                                    alpha = next
                                }
                            }
                            rows.append(runs)
                        }
                        r.record(key + "_coverage", rows)
                        withExtendedLifetime(c) {}
                    }
                }
            }
        }
    }
}
