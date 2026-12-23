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
func probe_UIKit_LayoutConstraints_removing_a_subtree(_ r: Recorder) {
    let root = stage(100, 100)
    let branch = box(root)
    let leaf = box(branch)
    let twig = box(leaf)
    let inside = leaf.topAnchor.constraint(equalTo: branch.topAnchor)
    let deep = twig.widthAnchor.constraint(equalTo: branch.widthAnchor)
    let outward = twig.leftAnchor.constraint(equalTo: root.leftAnchor)
    let top = branch.topAnchor.constraint(equalTo: root.topAnchor)
    NSLayoutConstraint.activate([inside, deep, outward, top])
    branch.removeFromSuperview()
    r.record("active", [inside.isActive, deep.isActive, outward.isActive, top.isActive])
    r.record("counts", [root.constraints.count, branch.constraints.count, leaf.constraints.count])
}
