// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_renderer_legacy_end(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let old = UIGraphicsGetCurrentContext()
    _ = renderer.image { c in
        UIGraphicsEndImageContext()
        r.record("current", UIGraphicsGetCurrentContext() === c.cgContext)
    }
    r.record("restored", UIGraphicsGetCurrentContext() === old)
}
