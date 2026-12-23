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
func probe_UIKit_LayoutConstraints_emerald_godwit_fenland(_ r: Recorder) {
    let log = PassLog()
    let parent = PassView(frame: CGRect(x: 0, y: 0, width: 90, height: 90))
    let first = PassView(frame: .zero)
    let second = PassView(frame: .zero)
    parent.label = "parent"
    first.label = "first"
    second.label = "second"
    for v in [parent, first, second] { v.log = log }
    parent.addSubview(first)
    parent.addSubview(second)
    parent.layoutIfNeeded()
    log.entries.removeAll()
    second.setNeedsUpdateConstraints()
    first.setNeedsUpdateConstraints()
    parent.setNeedsLayout()
    parent.layoutIfNeeded()
    r.record("order", log.entries)
    r.record("needs", [first.needsUpdateConstraints(), second.needsUpdateConstraints()])
}
