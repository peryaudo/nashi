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
func probe_UIKit_LayoutConstraints_system_spacing_from_container_edges(_ r: Recorder) {
    let root = stage(300, 300)
    let a = box(root)
    let b = box(root)
    NSLayoutConstraint.activate([
        a.leadingAnchor.constraint(equalToSystemSpacingAfter: root.leadingAnchor, multiplier: 1),
        a.topAnchor.constraint(equalToSystemSpacingBelow: root.topAnchor, multiplier: 1),
        a.widthAnchor.constraint(equalToConstant: 20),
        a.heightAnchor.constraint(equalToConstant: 20),
        b.leadingAnchor.constraint(equalToSystemSpacingAfter: root.layoutMarginsGuide.leadingAnchor, multiplier: 2),
        b.topAnchor.constraint(equalToSystemSpacingBelow: root.layoutMarginsGuide.topAnchor, multiplier: 2),
        b.widthAnchor.constraint(equalToConstant: 20),
        b.heightAnchor.constraint(equalToConstant: 20)])
    root.layoutIfNeeded()
    r.record("edge", a.frame)
    r.record("margins", b.frame)
}
