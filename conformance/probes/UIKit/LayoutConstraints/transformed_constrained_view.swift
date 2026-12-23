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
func probe_UIKit_LayoutConstraints_transformed_constrained_view(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(300, 300)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = box(root)
        let left = a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 40)
        NSLayoutConstraint.activate([left,
            a.topAnchor.constraint(equalTo: root.topAnchor, constant: 60),
            a.widthAnchor.constraint(equalToConstant: 100),
            a.heightAnchor.constraint(equalToConstant: 50)])
        a.transform = CGAffineTransform(scaleX: 2, y: 3)
        root.layoutIfNeeded()
        r.record(key + "frame", a.frame)
        r.record(key + "bounds", a.bounds)
        r.record(key + "center", a.center)
        left.constant = 80
        root.layoutIfNeeded()
        r.record(key + "movedFrame", a.frame)
        r.record(key + "movedCenter", a.center)
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "dirtiedFrame", a.frame)
        r.record(key + "dirtiedCenter", a.center)
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
