// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_masksToBounds_parent_child(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.masksToBounds = true
    r.record("parent", parent.masksToBounds)
    r.record("child", child.masksToBounds)
}
