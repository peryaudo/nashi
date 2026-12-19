// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: bounds_child_resize
@MainActor
func probe_UIKit_UIView_amber_leaf_trail(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    let child = UIView(frame: CGRect(x: 9, y: 17, width: 30, height: 20))
    v.addSubview(child)
    v.bounds = CGRect(x: -10, y: 40, width: 170, height: 140)
    r.record("frame", child.frame)
    r.record("center", child.center)
}
