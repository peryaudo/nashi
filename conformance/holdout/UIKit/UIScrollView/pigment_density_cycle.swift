// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_pigment_density_cycle(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 12, y: 19, width: 180, height: 125))
    v.isOpaque = false
    v.backgroundColor = UIColor(red: 0.7, green: 0.3, blue: 0.1, alpha: 1)
    r.record("solid", [v.isOpaque, v.layer.isOpaque])
    v.backgroundColor = UIColor(red: 0.7, green: 0.3, blue: 0.1, alpha: 0.25)
    r.record("translucent", [v.isOpaque, v.layer.isOpaque])
    v.backgroundColor = nil
    r.record("absent", [v.isOpaque, v.layer.isOpaque])
}
