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
    let root = stage(220, 220)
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
    r.record("first", a.frame)
    lower.priority = UILayoutPriority(602)
    root.layoutIfNeeded()
    r.record("swapped", a.frame)
}
