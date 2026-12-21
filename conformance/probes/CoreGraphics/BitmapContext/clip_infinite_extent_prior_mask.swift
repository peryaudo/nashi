// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_infinite_extent_prior_mask(_ r: Recorder) {
    let size = 32
    func context(priorWidth: Bool, rasterPath: Bool) -> CGContext {
        let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        if rasterPath {
            let rect = priorWidth
                ? CGRect(x: 4, y: 8, width: CGFloat.infinity, height: 5)
                : CGRect(x: 8, y: 4, width: 5, height: CGFloat.infinity)
            c.addRect(rect)
            c.clip()
        } else {
            // The nominal prior bounds, clipped to the bitmap, give a finite
            // rectangular control for the diagonal raster mask.
            let rect = priorWidth
                ? CGRect(x: 4, y: 8, width: size - 4, height: 5)
                : CGRect(x: 8, y: 4, width: 5, height: size - 4)
            c.clip(to: rect)
        }
        return c
    }
    func observe(_ c: CGContext, key: String) {
        let bounds = c.boundingBoxOfClipPath
        r.record(key + "_null", bounds.isNull)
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
    for priorWidth in [true, false] {
        for rasterPath in [false, true] {
            let prefix = "\(priorWidth ? "width" : "height")_\(rasterPath ? "path_prior" : "rect_prior")"
            observe(context(priorWidth: priorWidth, rasterPath: rasterPath), key: prefix + "_prior_only")
            for infiniteWidth in [true, false] {
                for finiteAxis in [CGFloat(4), 8, 12] {
                    for scaled in [false, true] {
                        let c = context(priorWidth: priorWidth, rasterPath: rasterPath)
                        if scaled { c.scaleBy(x: 1.5, y: 0.75) }
                        let rect = infiniteWidth
                            ? CGRect(x: 4, y: finiteAxis, width: CGFloat.infinity, height: 5)
                            : CGRect(x: finiteAxis, y: 4, width: 5, height: CGFloat.infinity)
                        c.addRect(rect)
                        c.clip()
                        c.concatenate(c.ctm.inverted())
                        let key = prefix + "_\(infiniteWidth ? "width" : "height")_\(finiteAxis)_\(scaled ? "scale" : "identity")"
                        observe(c, key: key)
                    }
                }
            }
        }
    }
}
