// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_opaque_assignment_with_background(_ r: Recorder) {
    for (key, alpha) in [("solid", CGFloat(1)), ("translucent", CGFloat(0.5))] {
        let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
        v.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: alpha)
        r.record(key + "Initial", [v.isOpaque, v.layer.isOpaque])
        v.isOpaque = false
        r.record(key + "AfterFalse", [v.isOpaque, v.layer.isOpaque])
        v.isOpaque = true
        r.record(key + "AfterTrue", [v.isOpaque, v.layer.isOpaque])
    }
}
