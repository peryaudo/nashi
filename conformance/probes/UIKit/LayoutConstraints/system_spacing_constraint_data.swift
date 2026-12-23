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
private func summary(_ c: NSLayoutConstraint, _ names: [(String, AnyObject)]) -> [String: Any] {
    func name(_ object: AnyObject?) -> String {
        guard let object else { return "nil" }
        return names.first { $0.1 === object }?.0 ?? "other"
    }
    return [
        "first": name(c.firstItem), "firstAttribute": c.firstAttribute.rawValue,
        "relation": c.relation.rawValue, "second": name(c.secondItem),
        "secondAttribute": c.secondAttribute.rawValue, "multiplier": Double(c.multiplier),
        "constant": Double(c.constant), "priority": Double(c.priority.rawValue), "active": c.isActive
    ]
}

@MainActor
func probe_UIKit_LayoutConstraints_system_spacing_constraint_data(_ r: Recorder) {
    let root = stage(300, 300)
    let a = box(root)
    let b = box(root)
    let names: [(String, AnyObject)] = [("root", root), ("a", a), ("b", b)]
    r.record("after", summary(b.leadingAnchor.constraint(equalToSystemSpacingAfter: a.trailingAnchor, multiplier: 1), names))
    r.record("afterAtLeast", summary(b.leadingAnchor.constraint(greaterThanOrEqualToSystemSpacingAfter: a.trailingAnchor, multiplier: 2), names))
    r.record("afterAtMost", summary(b.leftAnchor.constraint(lessThanOrEqualToSystemSpacingAfter: a.rightAnchor, multiplier: 0.5), names))
    r.record("below", summary(b.topAnchor.constraint(equalToSystemSpacingBelow: a.bottomAnchor, multiplier: 1), names))
    r.record("belowAtLeast", summary(b.topAnchor.constraint(greaterThanOrEqualToSystemSpacingBelow: a.bottomAnchor, multiplier: 2), names))
    r.record("belowAtMost", summary(b.topAnchor.constraint(lessThanOrEqualToSystemSpacingBelow: root.topAnchor, multiplier: 3), names))
}
