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
func probe_UIKit_LayoutConstraints_remove_constraint_from_other_view(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    let c = a.topAnchor.constraint(equalTo: root.topAnchor)
    c.isActive = true
    a.removeConstraint(c)
    r.record("active", c.isActive)
    r.record("holder", holders(c, [("root", root), ("a", a)]))
}
