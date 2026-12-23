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
func probe_UIKit_LayoutConstraints_constant_change_timing(_ r: Recorder) {
    let root = stage(200, 200)
    let a = box(root)
    let left = a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 10)
    NSLayoutConstraint.activate([left,
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.widthAnchor.constraint(equalToConstant: 30),
        a.heightAnchor.constraint(equalToConstant: 30)])
    root.layoutIfNeeded()
    r.record("first", a.frame)
    left.constant = 55
    r.record("changed", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
