// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SizedView: UIView {
    var content = CGSize(width: 40, height: 20)
    override var intrinsicContentSize: CGSize { content }
}

@MainActor
private func sized(_ parent: UIView, _ width: CGFloat, _ height: CGFloat) -> SizedView {
    let view = SizedView(frame: .zero)
    view.content = CGSize(width: width, height: height)
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_content_priority_change_after_layout(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(200, 50)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = sized(root, 60, 20)
        let b = sized(root, 80, 20)
        a.setContentHuggingPriority(UILayoutPriority(260), for: .horizontal)
        NSLayoutConstraint.activate([
            a.leftAnchor.constraint(equalTo: root.leftAnchor),
            b.leftAnchor.constraint(equalTo: a.rightAnchor),
            b.rightAnchor.constraint(equalTo: root.rightAnchor),
            a.topAnchor.constraint(equalTo: root.topAnchor),
            b.topAnchor.constraint(equalTo: root.topAnchor)])
        root.layoutIfNeeded()
        r.record(key + "first", [a.frame, b.frame])
        b.setContentHuggingPriority(UILayoutPriority(270), for: .horizontal)
        r.record(key + "changed", [a.frame, b.frame])
        root.layoutIfNeeded()
        r.record(key + "laidOut", [a.frame, b.frame])
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "dirtied", [a.frame, b.frame])
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
