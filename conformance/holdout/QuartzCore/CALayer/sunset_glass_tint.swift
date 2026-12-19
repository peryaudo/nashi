// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_sunset_glass_tint(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.opacity = 0.75
    r.record("parent", parent.opacity)
    r.record("child", child.opacity)
}
