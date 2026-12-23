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
    let root = stage(200, 200)
    let a = box(root)
    let old = a.topAnchor.constraint(equalTo: root.topAnchor, constant: 10)
    let new = a.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -10)
    NSLayoutConstraint.activate([old,
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        a.widthAnchor.constraint(equalToConstant: 30),
        a.heightAnchor.constraint(equalToConstant: 30)])
    root.layoutIfNeeded()
    r.record("first", a.frame)
    old.isActive = false
    new.isActive = true
    r.record("changed", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
