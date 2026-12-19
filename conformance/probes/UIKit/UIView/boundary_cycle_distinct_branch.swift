// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_boundary_cycle_distinct_branch(_ r: Recorder) {
    let root = UIView()
    let child = UIView()
    root.addSubview(child)
    let other = UIView()
    child.addSubview(other)
    r.record("newParent", other.superview === child)
    r.record("rootDetached", root.superview == nil)
    r.record("childParent", child.superview === root)
    r.record("childIsDescendant", child.isDescendant(of: root))
}
