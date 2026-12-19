// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_borderWidth_parent_child(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.borderWidth = 5
    r.record("parent", Double(parent.borderWidth))
    r.record("child", Double(child.borderWidth))
}
