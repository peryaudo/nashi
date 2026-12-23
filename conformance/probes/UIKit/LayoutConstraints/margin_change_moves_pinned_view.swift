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
func probe_UIKit_LayoutConstraints_margin_change_moves_pinned_view(_ r: Recorder) {
    let root = stage(200, 150)
    let a = box(root)
    let g = root.layoutMarginsGuide
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: g.leftAnchor),
        a.topAnchor.constraint(equalTo: g.topAnchor),
        a.rightAnchor.constraint(equalTo: g.rightAnchor),
        a.heightAnchor.constraint(equalToConstant: 10)])
    root.layoutIfNeeded()
    r.record("first", a.frame)
    root.layoutMargins = UIEdgeInsets(top: 30, left: 40, bottom: 0, right: 2)
    r.record("changed", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
