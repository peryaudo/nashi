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
func probe_UIKit_LayoutConstraints_removal_from_superview(_ r: Recorder) {
    let root = stage(100, 100)
    let parent = box(root)
    let a = box(parent)
    let b = box(parent)
    let toParent = a.topAnchor.constraint(equalTo: parent.topAnchor)
    let toSibling = a.rightAnchor.constraint(equalTo: b.leftAnchor)
    let own = a.widthAnchor.constraint(equalToConstant: 9)
    let other = b.topAnchor.constraint(equalTo: parent.topAnchor)
    NSLayoutConstraint.activate([toParent, toSibling, own, other])
    a.removeFromSuperview()
    r.record("active", [toParent.isActive, toSibling.isActive, own.isActive, other.isActive])
    r.record("parentCount", parent.constraints.count)
    r.record("ownCount", a.constraints.count)
    parent.addSubview(a)
    r.record("activeAgain", [toParent.isActive, toSibling.isActive, own.isActive, other.isActive])
    r.record("parentCountAgain", parent.constraints.count)
}
