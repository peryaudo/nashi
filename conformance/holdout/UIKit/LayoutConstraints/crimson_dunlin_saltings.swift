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
func probe_UIKit_LayoutConstraints_crimson_dunlin_saltings(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(320, 200)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = sized(root, 33, UIView.noIntrinsicMetric)
        let b = sized(root, 120, 48)
        NSLayoutConstraint.activate([
            a.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -4),
            a.topAnchor.constraint(equalTo: root.topAnchor, constant: 6),
            a.heightAnchor.constraint(equalToConstant: 17),
            b.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            b.centerYAnchor.constraint(equalTo: root.centerYAnchor)])
        let narrow = b.widthAnchor.constraint(lessThanOrEqualToConstant: 70)
        narrow.priority = UILayoutPriority(760)
        narrow.isActive = true
        root.layoutIfNeeded()
        r.record(key + "a", a.frame)
        r.record(key + "b", b.frame)
        narrow.priority = UILayoutPriority(740)
        root.layoutIfNeeded()
        r.record(key + "weaker", b.frame)
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "dirtied", b.frame)
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
