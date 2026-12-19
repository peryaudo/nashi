// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_canvas_ribbon_trim(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.borderWidth = -6
    r.record("parent", Double(parent.borderWidth))
    r.record("child", Double(child.borderWidth))
}
