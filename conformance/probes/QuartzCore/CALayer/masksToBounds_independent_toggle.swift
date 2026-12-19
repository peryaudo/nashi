// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_masksToBounds_independent_toggle(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.masksToBounds = true
    child.masksToBounds = true
    r.record("childWhileParentOn", child.masksToBounds)
    parent.masksToBounds = false
    r.record("parent", parent.masksToBounds)
    r.record("child", child.masksToBounds)
}
