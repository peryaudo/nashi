// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_jpeg_quality_nan(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let draw: UIGraphicsImageRenderer.DrawingActions = { c in
        c.cgContext.setFillColor(red: 0.4, green: 0.2, blue: 0.6, alpha: 1)
        c.fill(CGRect(x: 3, y: 4, width: 20, height: 12))
    }
    let bytes = renderer.jpegData(withCompressionQuality: CGFloat.nan, actions: draw)
    r.record("equal", [bytes == renderer.jpegData(withCompressionQuality: 0, actions: draw), bytes == renderer.jpegData(withCompressionQuality: 1, actions: draw)])
}
