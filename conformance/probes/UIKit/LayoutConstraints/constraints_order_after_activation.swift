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
func probe_UIKit_LayoutConstraints_constraints_order_after_activation(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    let list = (1...4).map { a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: CGFloat($0)) }
    for (index, c) in list.enumerated() { c.priority = UILayoutPriority(Float(100 + index)) }
    list[2].isActive = true
    list[0].isActive = true
    list[1].isActive = true
    list[3].isActive = true
    r.record("oneByOne", root.constraints.map { Double($0.constant) })
    NSLayoutConstraint.deactivate(list)
    r.record("afterDeactivate", root.constraints.count)
    NSLayoutConstraint.activate([list[3], list[1], list[0], list[2]])
    r.record("batch", root.constraints.map { Double($0.constant) })
    r.record("allActive", list.map { $0.isActive })
}
