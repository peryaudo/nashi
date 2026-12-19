// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class DirtyParentLog {
    var entries: [String] = []
}

@MainActor
private final class DirtyParentView: UIView {
    var label = "?"
    var log: DirtyParentLog?
    override func layoutSubviews() {
        log?.entries.append(label)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_layout_child_with_dirty_parent(_ r: Recorder) {
    let parent = DirtyParentView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = DirtyParentView(frame: CGRect(x: 10, y: 20, width: 30, height: 40))
    let log = DirtyParentLog()
    parent.label = "parent"
    child.label = "child"
    parent.log = log
    child.log = log
    parent.addSubview(child)
    parent.layoutIfNeeded()
    func step(_ name: String, _ work: () -> Void) {
        log.entries.removeAll()
        work()
        r.record(name, log.entries)
    }
    parent.setNeedsLayout()
    step("parentDirtyCallChild") { child.layoutIfNeeded() }
    step("parentDirtyCallParent") { parent.layoutIfNeeded() }
    parent.setNeedsLayout()
    child.setNeedsLayout()
    step("bothDirtyCallChild") { child.layoutIfNeeded() }
    step("bothDirtyCallParent") { parent.layoutIfNeeded() }
    step("clean") { parent.layoutIfNeeded(); child.layoutIfNeeded() }
}
