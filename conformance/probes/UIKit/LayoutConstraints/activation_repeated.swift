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
func probe_UIKit_LayoutConstraints_activation_repeated(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    let c = a.topAnchor.constraint(equalTo: root.topAnchor)
    c.isActive = false
    r.record("offWhenInactive", [c.isActive, root.constraints.count > 0])
    c.isActive = true
    c.isActive = true
    r.record("twice", root.constraints.filter { $0 === c }.count)
    NSLayoutConstraint.activate([c, c])
    r.record("batchTwice", root.constraints.filter { $0 === c }.count)
    c.isActive = false
    r.record("afterFalse", [c.isActive, root.constraints.contains { $0 === c }])
    NSLayoutConstraint.activate([])
    NSLayoutConstraint.deactivate([])
    r.record("empty", root.constraints.count)
}
