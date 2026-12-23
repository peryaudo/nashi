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
func probe_UIKit_LayoutConstraints_update_and_layout_pass_order_in_window(_ r: Recorder) {
    let log = PassLog()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    defer { window.isHidden = true }
    let parent = PassView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = PassView(frame: .zero)
    let grandchild = PassView(frame: .zero)
    parent.label = "parent"
    child.label = "child"
    grandchild.label = "grandchild"
    for v in [parent, child, grandchild] { v.log = log }
    child.translatesAutoresizingMaskIntoConstraints = false
    grandchild.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(child)
    child.addSubview(grandchild)
    window.addSubview(parent)
    window.isHidden = false
    NSLayoutConstraint.activate([
        child.leftAnchor.constraint(equalTo: parent.leftAnchor),
        child.topAnchor.constraint(equalTo: parent.topAnchor),
        child.widthAnchor.constraint(equalToConstant: 50),
        child.heightAnchor.constraint(equalToConstant: 50),
        grandchild.leftAnchor.constraint(equalTo: child.leftAnchor),
        grandchild.topAnchor.constraint(equalTo: child.topAnchor),
        grandchild.widthAnchor.constraint(equalToConstant: 10),
        grandchild.heightAnchor.constraint(equalToConstant: 10)])
    parent.layoutIfNeeded()
    log.entries.removeAll()
    for v in [parent, child, grandchild] { v.setNeedsUpdateConstraints() }
    r.record("needsBefore", [parent.needsUpdateConstraints(), child.needsUpdateConstraints(), grandchild.needsUpdateConstraints()])
    parent.setNeedsLayout()
    parent.layoutIfNeeded()
    r.record("order", log.entries)
    r.record("needsAfter", [parent.needsUpdateConstraints(), child.needsUpdateConstraints(), grandchild.needsUpdateConstraints()])
    log.entries.removeAll()
    parent.setNeedsLayout()
    parent.layoutIfNeeded()
    r.record("secondPass", log.entries)
}
