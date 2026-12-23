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
private func holders(_ c: NSLayoutConstraint, _ views: [(String, UIView)]) -> [String] {
    return views.filter { pair in pair.1.constraints.contains { $0 === c } }.map { $0.0 }
}

@MainActor
func probe_UIKit_LayoutConstraints_add_constraint_on_higher_ancestor(_ r: Recorder) {
    let root = stage(100, 100)
    let parent = box(root)
    let a = box(parent)
    let views: [(String, UIView)] = [("root", root), ("parent", parent), ("a", a)]
    let c = a.topAnchor.constraint(equalTo: parent.topAnchor)
    root.addConstraint(c)
    r.record("active", c.isActive)
    r.record("holder", holders(c, views))
    c.isActive = true
    r.record("afterSetTrue", holders(c, views))
    c.isActive = false
    r.record("afterSetFalse", holders(c, views))
    r.record("inactive", c.isActive)
}
