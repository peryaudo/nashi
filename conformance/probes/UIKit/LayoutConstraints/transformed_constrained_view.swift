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
    let root = stage(300, 300)
    let a = box(root)
    let left = a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 40)
    NSLayoutConstraint.activate([left,
        a.topAnchor.constraint(equalTo: root.topAnchor, constant: 60),
        a.widthAnchor.constraint(equalToConstant: 100),
        a.heightAnchor.constraint(equalToConstant: 50)])
    a.transform = CGAffineTransform(scaleX: 2, y: 3)
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    r.record("bounds", a.bounds)
    r.record("center", a.center)
    left.constant = 80
    root.layoutIfNeeded()
    r.record("movedFrame", a.frame)
    r.record("movedCenter", a.center)
}
