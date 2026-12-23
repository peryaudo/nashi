// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_optional_priority_change(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(200, 200)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = box(root)
        let small = a.widthAnchor.constraint(equalToConstant: 40)
        let large = a.widthAnchor.constraint(equalToConstant: 120)
        small.priority = UILayoutPriority(600)
        large.priority = UILayoutPriority(500)
        NSLayoutConstraint.activate([small, large,
            a.leftAnchor.constraint(equalTo: root.leftAnchor),
            a.topAnchor.constraint(equalTo: root.topAnchor),
            a.heightAnchor.constraint(equalToConstant: 30)])
        root.layoutIfNeeded()
        r.record(key + "first", a.frame)
        large.priority = UILayoutPriority(700)
        r.record(key + "changed", a.frame)
        root.layoutIfNeeded()
        r.record(key + "laidOut", a.frame)
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "dirtied", a.frame)
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
