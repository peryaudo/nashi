// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_canvas_window_shut(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    child.masksToBounds = true
    parent.masksToBounds = true
    parent.masksToBounds = false
    r.record("parent", parent.masksToBounds)
    r.record("child", child.masksToBounds)
}
