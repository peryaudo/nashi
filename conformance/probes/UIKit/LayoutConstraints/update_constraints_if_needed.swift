// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class PassLog {
    var entries: [String] = []
}

private final class PassView: UIView {
    var label = ""
    var log: PassLog?
    var onLayout: (() -> Void)?
    override func updateConstraints() {
        log?.entries.append("update:" + label)
        super.updateConstraints()
    }
    override func layoutSubviews() {
        log?.entries.append("layout:" + label)
        super.layoutSubviews()
        onLayout?()
    }
}

@MainActor
func probe_UIKit_LayoutConstraints_update_constraints_if_needed(_ r: Recorder) {
    let log = PassLog()
    let parent = PassView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = PassView(frame: .zero)
    parent.label = "parent"
    child.label = "child"
    parent.log = log
    child.log = log
    parent.addSubview(child)
    parent.layoutIfNeeded()
    log.entries.removeAll()
    parent.updateConstraintsIfNeeded()
    r.record("clean", log.entries)
    log.entries.removeAll()
    child.setNeedsUpdateConstraints()
    r.record("requested", [parent.needsUpdateConstraints(), child.needsUpdateConstraints()])
    parent.updateConstraintsIfNeeded()
    r.record("ran", log.entries)
    r.record("needs", child.needsUpdateConstraints())
}
