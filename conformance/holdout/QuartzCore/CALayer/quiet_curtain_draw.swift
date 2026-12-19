// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_quiet_curtain_draw(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    child.isHidden = true
    parent.isHidden = true
    parent.isHidden = false
    r.record("parent", parent.isHidden)
    r.record("child", child.isHidden)
}
