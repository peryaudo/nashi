// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_opaque_background_false(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.isOpaque = false
    v.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    r.record("solid", [v.isOpaque, v.layer.isOpaque])
    v.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5)
    r.record("translucent", [v.isOpaque, v.layer.isOpaque])
    v.backgroundColor = nil
    r.record("absent", [v.isOpaque, v.layer.isOpaque])
}
