// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_clip_singular_ctm(_ r: Recorder) {
    let rect = CGRect(x: 16, y: 16, width: 32, height: 32)
    let full = CGRect(x: 0, y: 0, width: 64, height: 64)
    for direct in [false, true] {
        let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let key = direct ? "rectangle" : "path"
        func recordBounds(_ stage: String) {
            let bounds = c.boundingBoxOfClipPath
            r.record("\(key)_\(stage)_null", bounds.isNull)
            r.record("\(key)_\(stage)_bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
        }
        func recordPixels(_ stage: String) {
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            r.record("\(key)_\(stage)_pixels", [(8, 8), (32, 32), (55, 55)].map { x, row in
                (0..<4).map { Int(bytes[row * c.bytesPerRow + x * 4 + $0]) }
            })
        }
        c.setFillColor(red: 1, green: 0.25, blue: 0, alpha: 1)
        c.saveGState()
        c.scaleBy(x: 0, y: 1)
        recordBounds("before")
        if direct {
            c.clip(to: rect)
        } else {
            c.addRect(rect)
            r.record("path_empty_before_clip", c.isPathEmpty)
            c.clip()
        }
        r.record("\(key)_empty_after_clip", c.isPathEmpty)
        recordBounds("after")
        c.fill(full)
        recordPixels("finite_fill")
        c.fill(CGRect.infinite)
        recordPixels("infinite_fill")

        // Restoring the saved graphics state restores both the CTM and clip.
        c.restoreGState()
        recordBounds("restored")
        c.fill(full)
        recordPixels("restored_fill")
        withExtendedLifetime(c) {}
    }
}
