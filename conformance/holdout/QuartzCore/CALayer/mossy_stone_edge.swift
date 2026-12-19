// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_mossy_stone_edge(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.addSublayer(child)
    parent.cornerRadius = -8
    r.record("parent", parent.cornerRadius)
    r.record("child", child.cornerRadius)
}
