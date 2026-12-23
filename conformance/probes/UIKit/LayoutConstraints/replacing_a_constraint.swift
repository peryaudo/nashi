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
func probe_UIKit_LayoutConstraints_replacing_a_constraint(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(200, 200)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = box(root)
        let old = a.topAnchor.constraint(equalTo: root.topAnchor, constant: 10)
        let new = a.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -10)
        NSLayoutConstraint.activate([old,
            a.leftAnchor.constraint(equalTo: root.leftAnchor),
            a.widthAnchor.constraint(equalToConstant: 30),
            a.heightAnchor.constraint(equalToConstant: 30)])
        root.layoutIfNeeded()
        r.record(key + "first", a.frame)
        old.isActive = false
        new.isActive = true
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
