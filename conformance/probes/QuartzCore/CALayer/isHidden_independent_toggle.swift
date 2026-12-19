// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_isHidden_independent_toggle(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.isHidden = true
    child.isHidden = true
    r.record("childWhileParentOn", child.isHidden)
    parent.isHidden = false
    r.record("parent", parent.isHidden)
    r.record("child", child.isHidden)
}
