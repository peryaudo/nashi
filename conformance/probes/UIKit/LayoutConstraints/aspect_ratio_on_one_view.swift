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
func probe_UIKit_LayoutConstraints_aspect_ratio_on_one_view(_ r: Recorder) {
    let root = stage(300, 300)
    let a = box(root)
    let b = box(root)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.widthAnchor.constraint(equalToConstant: 90),
        a.heightAnchor.constraint(equalTo: a.widthAnchor, multiplier: 0.5),
        b.leftAnchor.constraint(equalTo: root.leftAnchor),
        b.topAnchor.constraint(equalTo: a.bottomAnchor),
        b.heightAnchor.constraint(equalToConstant: 40),
        b.widthAnchor.constraint(equalTo: b.heightAnchor, multiplier: 2.5, constant: 3)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
