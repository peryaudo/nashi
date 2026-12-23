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
    func scenario(_ key: String, _ window: UIWindow?) {
        let log = PassLog()
        let root = PassView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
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
        r.record(key + "first", count())
        root.layoutIfNeeded()
        r.record(key + "idle", count())
        left.constant = 40
        r.record(key + "immediately", count())
        root.layoutIfNeeded()
        r.record(key + "afterConstant", count())
        left.constant = 40
        root.layoutIfNeeded()
        r.record(key + "sameConstant", count())
        left.isActive = false
        a.rightAnchor.constraint(equalTo: root.rightAnchor).isActive = true
        root.layoutIfNeeded()
        r.record(key + "afterSwap", count())
        r.record(key + "frame", a.frame)
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "forcedCount", count())
        r.record(key + "dirtied", a.frame)
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
