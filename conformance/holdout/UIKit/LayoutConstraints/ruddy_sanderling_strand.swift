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
func probe_UIKit_LayoutConstraints_ruddy_sanderling_strand(_ r: Recorder) {
    let root = stage(140, 140)
    let a = box(root)
    let list = [7, 3, 9].map { a.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat($0)) }
    list[0].priority = UILayoutPriority(20)
    list[1].priority = UILayoutPriority(30)
    list[2].priority = UILayoutPriority(10)
    list[2].isActive = true
    NSLayoutConstraint.activate([list[0], list[1]])
    r.record("order", root.constraints.map { Double($0.constant) })
    list[0].isActive = false
    list[0].isActive = true
    r.record("reactivated", root.constraints.map { Double($0.constant) })
}
