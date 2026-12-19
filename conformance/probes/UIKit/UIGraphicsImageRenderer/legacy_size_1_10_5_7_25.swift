// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_size_1_10_5_7_25(_ r: Recorder) {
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

    let old = UIGraphicsGetCurrentContext()
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 10.5, height: 7.25), false, 1)
    if let c = UIGraphicsGetCurrentContext() { r.record("state", state(c)) }
    if let im = UIGraphicsGetImageFromCurrentImageContext() { r.record("image", info(im)) }
    r.record("pushed", UIGraphicsGetCurrentContext() !== old)
    UIGraphicsEndImageContext()
    r.record("restored", UIGraphicsGetCurrentContext() === old)
}
