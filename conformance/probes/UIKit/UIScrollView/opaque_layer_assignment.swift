// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_opaque_layer_assignment(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.layer.isOpaque = false
    r.record("afterLayerFalse", [v.isOpaque, v.layer.isOpaque])
    v.isOpaque = false
    v.layer.isOpaque = true
    r.record("afterLayerTrue", [v.isOpaque, v.layer.isOpaque])
}
