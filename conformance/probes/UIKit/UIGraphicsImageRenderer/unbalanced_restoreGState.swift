// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_unbalanced_restoreGState(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let im = renderer.image { c in
        c.cgContext.restoreGState()
        c.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
    }
    r.record("scale", im.scale)
    _ = renderer.image { c in r.record("clip", c.cgContext.boundingBoxOfClipPath) }
}
