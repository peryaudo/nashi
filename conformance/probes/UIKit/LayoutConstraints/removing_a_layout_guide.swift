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
func probe_UIKit_LayoutConstraints_removing_a_layout_guide(_ r: Recorder) {
    let root = stage(100, 100)
    let guide = UILayoutGuide()
    root.addLayoutGuide(guide)
    let a = box(root)
    let edge = guide.topAnchor.constraint(equalTo: root.topAnchor)
    let size = guide.widthAnchor.constraint(equalToConstant: 4)
    let use = a.leftAnchor.constraint(equalTo: guide.rightAnchor)
    NSLayoutConstraint.activate([edge, size, use])
    r.record("before", root.constraints.count)
    root.removeLayoutGuide(guide)
    r.record("active", [edge.isActive, size.isActive, use.isActive])
    r.record("count", root.constraints.count)
    r.record("owner", guide.owningView == nil)
    r.record("guides", root.layoutGuides.contains { $0 === guide })
}
