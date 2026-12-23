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
func probe_UIKit_LayoutConstraints_add_constraint_on_closest_ancestor(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    let c = a.topAnchor.constraint(equalTo: root.topAnchor)
    let d = a.widthAnchor.constraint(equalToConstant: 5)
    r.record("before", [c.isActive, d.isActive])
    root.addConstraint(c)
    a.addConstraints([d])
    r.record("after", [c.isActive, d.isActive])
    r.record("holders", [holders(c, [("root", root), ("a", a)]), holders(d, [("root", root), ("a", a)])])
    root.removeConstraint(c)
    a.removeConstraints([d])
    r.record("removed", [c.isActive, d.isActive])
    r.record("counts", [root.constraints.count, a.constraints.count])
}
