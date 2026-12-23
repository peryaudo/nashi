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
func probe_UIKit_LayoutConstraints_tawny_grebe_reedbed(_ r: Recorder) {
    let root = stage(180, 140)
    root.layoutMargins = UIEdgeInsets(top: 6, left: 14, bottom: 22, right: 3)
    let a = box(root)
    let g = root.layoutMarginsGuide
    NSLayoutConstraint.activate([
        a.rightAnchor.constraint(equalTo: g.rightAnchor),
        a.bottomAnchor.constraint(equalTo: g.bottomAnchor),
        a.widthAnchor.constraint(equalTo: g.widthAnchor, multiplier: 0.5),
        a.heightAnchor.constraint(equalTo: g.heightAnchor, multiplier: 0.5)])
    root.layoutIfNeeded()
    r.record("first", a.frame)
    root.layoutMargins = UIEdgeInsets(top: 0, left: -4, bottom: 0, right: 30)
    root.layoutIfNeeded()
    r.record("second", a.frame)
    r.record("guide", g.layoutFrame)
}
