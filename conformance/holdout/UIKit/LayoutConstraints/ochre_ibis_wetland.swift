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
private func pin(_ view: UIView, _ parent: UIView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
    NSLayoutConstraint.activate([
        view.leftAnchor.constraint(equalTo: parent.leftAnchor, constant: x),
        view.topAnchor.constraint(equalTo: parent.topAnchor, constant: y),
        view.widthAnchor.constraint(equalToConstant: w),
        view.heightAnchor.constraint(equalToConstant: h)
    ])
}

@MainActor
func probe_UIKit_LayoutConstraints_ochre_ibis_wetland(_ r: Recorder) {
    let root = stage(280, 280)
    let a = box(root)
    let b = box(root)
    pin(a, root, 30, 40, 50, 60)
    NSLayoutConstraint.activate([
        b.leftAnchor.constraint(equalToSystemSpacingAfter: a.rightAnchor, multiplier: 3),
        b.topAnchor.constraint(equalToSystemSpacingBelow: a.bottomAnchor, multiplier: 0.5),
        b.widthAnchor.constraint(equalToConstant: 15),
        b.heightAnchor.constraint(equalToConstant: 15)])
    root.layoutIfNeeded()
    r.record("b", b.frame)
}
