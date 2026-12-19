// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_opal_sunset_brook(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let original = UIGraphicsGetCurrentContext()
    _ = renderer.image { c in
        r.record("during", UIGraphicsGetCurrentContext() === c.cgContext)
        r.record("legacyImage", UIGraphicsGetImageFromCurrentImageContext() != nil)
    }
    r.record("restored", UIGraphicsGetCurrentContext() === original)
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 17, height: 11), false, 1)
    defer { UIGraphicsEndImageContext() }
    let outer = UIGraphicsGetCurrentContext()
    _ = renderer.image { c in r.record("nested", UIGraphicsGetCurrentContext() === c.cgContext) }
    r.record("outerRestored", UIGraphicsGetCurrentContext() === outer)
}
