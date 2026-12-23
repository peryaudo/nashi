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
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
func probe_UIKit_LayoutConstraints_layout_subviews_counts_after_changes(_ r: Recorder) {
    let log = PassLog()
    let root = PassView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    root.label = "root"
    root.log = log
    let a = box(root)
    let left = a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 10)
    NSLayoutConstraint.activate([left,
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.widthAnchor.constraint(equalToConstant: 30),
        a.heightAnchor.constraint(equalToConstant: 30)])
    func count() -> Int {
        let n = log.entries.filter { $0 == "layout:root" }.count
        log.entries.removeAll()
        return n
    }
    root.layoutIfNeeded()
    r.record("first", count())
    root.layoutIfNeeded()
    r.record("idle", count())
    left.constant = 40
    r.record("immediately", count())
    root.layoutIfNeeded()
    r.record("afterConstant", count())
    left.constant = 40
    root.layoutIfNeeded()
    r.record("sameConstant", count())
    left.isActive = false
    a.rightAnchor.constraint(equalTo: root.rightAnchor).isActive = true
    root.layoutIfNeeded()
    r.record("afterSwap", count())
    r.record("frame", a.frame)
}
