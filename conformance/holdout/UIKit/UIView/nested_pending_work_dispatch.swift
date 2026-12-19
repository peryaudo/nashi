// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class PendingWorkDispatchLog {
    var entries: [String] = []
}

@MainActor
private final class PendingWorkDispatchView: UIView {
    var label = "?"
    var log: PendingWorkDispatchLog?
    override func layoutSubviews() {
        log?.entries.append(label)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_nested_pending_work_dispatch(_ r: Recorder) {
    let parent = PendingWorkDispatchView(frame: CGRect(x: 0, y: 0, width: 140, height: 160))
    let child = PendingWorkDispatchView(frame: CGRect(x: 12, y: 15, width: 70, height: 55))
    let log = PendingWorkDispatchLog()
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
