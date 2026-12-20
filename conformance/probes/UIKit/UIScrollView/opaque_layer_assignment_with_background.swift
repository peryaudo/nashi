// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_opaque_layer_assignment_with_background(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5)
    v.layer.isOpaque = true
    r.record("afterLayerTrue", [v.isOpaque, v.layer.isOpaque])
    v.layer.isOpaque = false
    r.record("afterLayerFalse", [v.isOpaque, v.layer.isOpaque])
}
