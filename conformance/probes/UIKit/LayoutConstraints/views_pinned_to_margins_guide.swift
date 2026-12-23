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
func probe_UIKit_LayoutConstraints_views_pinned_to_margins_guide(_ r: Recorder) {
    let root = stage(200, 150)
    root.layoutMargins = UIEdgeInsets(top: 11, left: 13, bottom: 17, right: 19)
    let a = box(root)
    let g = root.layoutMarginsGuide
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: g.leftAnchor),
        a.topAnchor.constraint(equalTo: g.topAnchor),
        a.rightAnchor.constraint(equalTo: g.rightAnchor),
        a.bottomAnchor.constraint(equalTo: g.bottomAnchor)])
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    r.record("guide", g.layoutFrame)
}
