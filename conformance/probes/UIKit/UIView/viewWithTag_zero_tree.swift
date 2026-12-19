// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_viewWithTag_zero_tree(_ r: Recorder) {
    let root = UIView()
    let child = UIView()
    let grandchild = UIView()
    root.addSubview(child)
    child.addSubview(grandchild)

    r.record("untaggedReceiver", root.viewWithTag(0) === root)
    root.tag = 17
    r.record("untaggedChild", root.viewWithTag(0) === child)
    child.tag = -23
    r.record("untaggedGrandchild", root.viewWithTag(0) === grandchild)
    grandchild.tag = 31
    r.record("noZeroTag", root.viewWithTag(0) == nil)
}
