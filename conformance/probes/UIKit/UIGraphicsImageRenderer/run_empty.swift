// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_run_empty(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 0, height: 0), format: f)

    var ran = false
    do {
        try renderer.runDrawingActions { _ in ran = true }
        r.record("threw", false)
    } catch { r.record("threw", true) }
    r.record("ran", ran)
}
