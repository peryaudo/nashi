// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_entry_scale_1(_ r: Recorder) {
    func rectValues(_ rect: CGRect) -> [Double] {
        [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height].map { Double($0) }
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
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 40, height: 30), false, 1)
    defer { UIGraphicsEndImageContext() }
    if let c = UIGraphicsGetCurrentContext() { r.record("state", state(c)) } else { r.record("missing", true) }
}
