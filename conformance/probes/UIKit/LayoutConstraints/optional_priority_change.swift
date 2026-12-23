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
    let root = stage(200, 200)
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
    r.record("first", a.frame)
    large.priority = UILayoutPriority(700)
    r.record("changed", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
