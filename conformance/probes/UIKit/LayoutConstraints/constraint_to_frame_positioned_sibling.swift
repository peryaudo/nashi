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
func probe_UIKit_LayoutConstraints_constraint_to_frame_positioned_sibling(_ r: Recorder) {
    let root = stage(300, 300)
    let a = UIView(frame: CGRect(x: 25, y: 35, width: 60, height: 45))
    root.addSubview(a)
    let b = box(root)
    NSLayoutConstraint.activate([
        b.leftAnchor.constraint(equalTo: a.rightAnchor, constant: 5),
        b.topAnchor.constraint(equalTo: a.bottomAnchor, constant: 7),
        b.widthAnchor.constraint(equalTo: a.widthAnchor),
        b.heightAnchor.constraint(equalTo: a.heightAnchor, multiplier: 2)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
    a.frame = CGRect(x: 1, y: 2, width: 20, height: 10)
    root.layoutIfNeeded()
    r.record("moved", b.frame)
}
