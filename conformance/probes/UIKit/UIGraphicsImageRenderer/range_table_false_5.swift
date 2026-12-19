// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_range_table_false_5(_ r: Recorder) {
    func rectValues(_ rect: CGRect) -> [Double] {
        [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { Double($0) }
    }

    func sizeValues(_ size: CGSize) -> [Double] {
        [Double(size.width), Double(size.height)]
    }

    func info(_ im: UIImage) -> [String: Any] {
        var result: [String: Any] = ["size": sizeValues(im.size), "scale": Double(im.scale), "orientation": im.imageOrientation.rawValue]
        if let cg = im.cgImage {
            result["width"] = cg.width
            result["height"] = cg.height
            result["bits"] = [cg.bitsPerComponent, cg.bitsPerPixel]
            result["alpha"] = cg.alphaInfo.rawValue
            result["bitmap"] = cg.bitmapInfo.rawValue
            result["space"] = cg.colorSpace?.name as String?
            result["model"] = cg.colorSpace?.model.rawValue
        }
        return result
    }
    func state(_ c: CGContext) -> [String: Any] {
        let t = c.ctm
        let u = c.userSpaceToDeviceSpaceTransform
        return ["ctm": [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }, "device": [u.a, u.b, u.c, u.d, u.tx, u.ty].map { Double($0) },
                "clip": rectValues(c.boundingBoxOfClipPath), "empty": c.isPathEmpty, "interpolation": c.interpolationQuality.rawValue,
                "width": c.width, "height": c.height, "bits": [c.bitsPerComponent,c.bitsPerPixel],
                "row": c.bytesPerRow, "alpha": c.alphaInfo.rawValue, "bitmap": c.bitmapInfo.rawValue,
                "space": (c.colorSpace?.name as String?) as Any]
    }

    for range in [UIGraphicsImageRendererFormat.Range.unspecified, .automatic, .extended, .standard] {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1
        f.opaque = false
        f.preferredRange = range
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 12), format: f)
        let key = String(range.rawValue)
        let im = renderer.image { c in
            r.record("context_" + key, state(c.cgContext))
            let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
            c.cgContext.setFillColor(CGColor(colorSpace: space, components: [1.2, 0.3, 0.1, 1])!)
            c.fill(CGRect(x: 3, y: 3, width: 12, height: 6))
        }
        r.record("image_" + key, info(im))
    }
}
