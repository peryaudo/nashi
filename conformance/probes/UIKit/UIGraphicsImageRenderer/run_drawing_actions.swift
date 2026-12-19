// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_run_drawing_actions(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    var events: [String] = []
    var first: UIGraphicsRendererContext?
    do {
        try renderer.runDrawingActions({ c in
            first = c
            events.append("draw")
            r.record("drawingCurrent", UIGraphicsGetCurrentContext() === c.cgContext)
        }, completionActions: { c in
            events.append("completion")
            r.record("same", first === c)
            r.record("completionCurrent", UIGraphicsGetCurrentContext() === c.cgContext)
            c.fill(CGRect(x: 3, y: 4, width: 12, height: 8))
        })
        try renderer.runDrawingActions { _ in events.append("default") }
        r.record("threw", false)
    } catch { r.record("threw", true) }
    r.record("events", events)
}
