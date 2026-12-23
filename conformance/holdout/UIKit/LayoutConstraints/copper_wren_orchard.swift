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
func probe_UIKit_LayoutConstraints_copper_wren_orchard(_ r: Recorder) {
    let root = stage(150, 150)
    let outer = box(root)
    let inner = box(outer)
    let views: [(String, UIView)] = [("root", root), ("outer", outer), ("inner", inner)]
    let c = inner.widthAnchor.constraint(equalToConstant: 14)
    outer.addConstraint(c)
    r.record("added", [c.isActive])
    r.record("holder", holders(c, views))
    outer.removeConstraint(c)
    r.record("removed", [c.isActive])
    root.addConstraints([c])
    r.record("again", holders(c, views))
    NSLayoutConstraint.deactivate([c])
    r.record("off", holders(c, views))
}
