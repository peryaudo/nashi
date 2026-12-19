// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_boundary_cycle_precondition(_ r: Recorder) {
    let root = UIView()
    let child = UIView()
    root.addSubview(child)
    r.record("rootDetached", root.superview == nil)
    r.record("childParent", child.superview === root)
    r.record("childIsDescendant", child.isDescendant(of: root))
}
