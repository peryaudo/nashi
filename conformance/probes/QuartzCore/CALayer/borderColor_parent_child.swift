// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_borderColor_parent_child(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.borderColor = CGColor(gray: 0.45, alpha: 0.5)
    r.record("parent", parent.borderColor?.components?.map { Double($0) })
    r.record("child", child.borderColor?.components?.map { Double($0) })
}
