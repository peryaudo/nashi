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
func probe_UIKit_LayoutConstraints_quiet_falcon_bluff(_ r: Recorder) {
    let root = stage(330, 240)
    let a = box(root)
    let b = box(root)
    NSLayoutConstraint.activate([
        a.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -7),
        a.centerXAnchor.constraint(equalTo: root.centerXAnchor, constant: 25),
        a.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -9),
        a.centerYAnchor.constraint(equalTo: root.centerYAnchor, constant: 31),
        b.trailingAnchor.constraint(equalTo: a.leadingAnchor, constant: -4),
        b.widthAnchor.constraint(equalTo: root.widthAnchor, multiplier: 0.2, constant: 1),
        b.lastBaselineAnchor.constraint(equalTo: a.firstBaselineAnchor),
        b.heightAnchor.constraint(equalTo: b.widthAnchor, multiplier: 0.3)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
