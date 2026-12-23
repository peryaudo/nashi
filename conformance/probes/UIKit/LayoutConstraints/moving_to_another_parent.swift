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
func probe_UIKit_LayoutConstraints_moving_to_another_parent(_ r: Recorder) {
    let root = stage(100, 100)
    let first = box(root)
    let second = box(root)
    let a = box(first)
    let toParent = a.topAnchor.constraint(equalTo: first.topAnchor)
    let toRoot = a.leftAnchor.constraint(equalTo: root.leftAnchor)
    let own = a.heightAnchor.constraint(equalToConstant: 9)
    NSLayoutConstraint.activate([toParent, toRoot, own])
    second.addSubview(a)
    r.record("active", [toParent.isActive, toRoot.isActive, own.isActive])
    r.record("counts", [root.constraints.count, first.constraints.count, second.constraints.count, a.constraints.count])
}
