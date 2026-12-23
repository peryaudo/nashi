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
func probe_UIKit_LayoutConstraints_drifting_lantern_meadow(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = stage(260, 180)
        if let window {
            root.frame.origin = CGPoint(x: 20, y: 200)
            window.addSubview(root)
        }
        let a = box(root)
        let guide = UILayoutGuide()
        root.addLayoutGuide(guide)
        let right = guide.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -22)
        NSLayoutConstraint.activate([right,
            guide.topAnchor.constraint(equalTo: root.topAnchor, constant: 33),
            guide.widthAnchor.constraint(equalToConstant: 44),
            guide.heightAnchor.constraint(equalToConstant: 55),
            a.leftAnchor.constraint(equalTo: guide.leftAnchor),
            a.topAnchor.constraint(equalTo: guide.bottomAnchor, constant: 3),
            a.widthAnchor.constraint(equalTo: guide.widthAnchor),
            a.heightAnchor.constraint(equalToConstant: 11)])
        r.record(key + "early", [a.frame, guide.layoutFrame])
        root.layoutIfNeeded()
        r.record(key + "first", [a.frame, guide.layoutFrame])
        right.constant = -100
        r.record(key + "changed", [a.frame, guide.layoutFrame])
        root.layoutIfNeeded()
        r.record(key + "second", [a.frame, guide.layoutFrame])
        root.frame = CGRect(x: 0, y: 0, width: 400, height: 180)
        root.layoutIfNeeded()
        r.record(key + "resized", [a.frame, guide.layoutFrame])
        root.setNeedsLayout()
        root.layoutIfNeeded()
        r.record(key + "dirtied", [a.frame, guide.layoutFrame])
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
