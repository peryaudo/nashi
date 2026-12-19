// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_cornerRadius_parent_child(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.cornerRadius = 12
    r.record("parent", parent.cornerRadius)
    r.record("child", child.cornerRadius)
}
