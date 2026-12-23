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
func probe_UIKit_LayoutConstraints_system_spacing_from_baselines_and_centers(_ r: Recorder) {
    let root = stage(300, 300)
    let a = box(root)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 10),
        a.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
        a.widthAnchor.constraint(equalToConstant: 60),
        a.heightAnchor.constraint(equalToConstant: 40)])
    let b = box(root)
    let c = box(root)
    let d = box(root)
    let e = box(root)
    let belowBaseline = b.topAnchor.constraint(equalToSystemSpacingBelow: a.lastBaselineAnchor, multiplier: 1)
    let belowCenter = c.topAnchor.constraint(equalToSystemSpacingBelow: a.centerYAnchor, multiplier: 1)
    let afterCenter = d.leadingAnchor.constraint(equalToSystemSpacingAfter: a.centerXAnchor, multiplier: 1)
    let centerToCenter = e.centerYAnchor.constraint(equalToSystemSpacingBelow: a.centerYAnchor, multiplier: 2)
    NSLayoutConstraint.activate([belowBaseline, belowCenter, afterCenter, centerToCenter,
        b.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 100),
        c.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 130),
        d.topAnchor.constraint(equalTo: root.topAnchor, constant: 200),
        e.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 160)])
    for v in [b, c, d, e] {
        NSLayoutConstraint.activate([
            v.widthAnchor.constraint(equalToConstant: 20),
            v.heightAnchor.constraint(equalToConstant: 20)])
    }
    root.layoutIfNeeded()
    r.record("frames", [b.frame, c.frame, d.frame, e.frame])
    r.record("constants", [belowBaseline, belowCenter, afterCenter, centerToCenter].map { Double($0.constant) })
    r.record("multipliers", [belowBaseline, belowCenter, afterCenter, centerToCenter].map { Double($0.multiplier) })
}
