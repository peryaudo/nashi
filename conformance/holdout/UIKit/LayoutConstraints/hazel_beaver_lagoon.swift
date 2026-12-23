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
func probe_UIKit_LayoutConstraints_hazel_beaver_lagoon(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(220, 220)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = box(root)
        let low = a.widthAnchor.constraint(equalToConstant: 500)
        let lower = a.widthAnchor.constraint(equalToConstant: 30)
        let tall = a.heightAnchor.constraint(equalToConstant: 5)
        low.priority = UILayoutPriority(601)
        lower.priority = UILayoutPriority(600)
        tall.priority = UILayoutPriority(10)
        NSLayoutConstraint.activate([low, lower, tall,
            a.widthAnchor.constraint(lessThanOrEqualTo: root.widthAnchor, constant: -40),
            a.heightAnchor.constraint(greaterThanOrEqualToConstant: 65),
            a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 12),
            a.topAnchor.constraint(equalTo: root.topAnchor, constant: 13)])
        root.layoutIfNeeded()
        r.record(key + "first", a.frame)
        lower.priority = UILayoutPriority(602)
        root.layoutIfNeeded()
        r.record(key + "swapped", a.frame)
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
