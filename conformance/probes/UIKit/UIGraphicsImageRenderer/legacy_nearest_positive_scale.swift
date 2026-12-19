// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_legacy_nearest_positive_scale(_ r: Recorder) {
    let old = UIGraphicsGetCurrentContext()
    r.record("beforeNil", old == nil)
    let size = CGSize(width: 20, height: 12)
    UIGraphicsBeginImageContextWithOptions(size, false, 0.5)
    if let c = UIGraphicsGetCurrentContext() {
        r.record("pixels", [c.width, c.height])
    }
    if let image = UIGraphicsGetImageFromCurrentImageContext() {
        r.record("size", [Double(image.size.width), Double(image.size.height)])
        r.record("scale", Double(image.scale))
    }
    UIGraphicsEndImageContext()
    r.record("restored", UIGraphicsGetCurrentContext() === old)
}
