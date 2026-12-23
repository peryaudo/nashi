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
func probe_UIKit_LayoutConstraints_y_anchor_constraint_family(_ r: Recorder) {
    let root = stage(400, 600)
    let a = box(root)
    let b = box(root)
    let names: [(String, AnyObject)] = [("a", a), ("b", b)]
    r.record("equal", summary(a.topAnchor.constraint(equalTo: b.bottomAnchor), names))
    r.record("equalC", summary(a.bottomAnchor.constraint(equalTo: b.topAnchor, constant: -9), names))
    r.record("greater", summary(a.centerYAnchor.constraint(greaterThanOrEqualTo: b.centerYAnchor), names))
    r.record("greaterC", summary(a.firstBaselineAnchor.constraint(greaterThanOrEqualTo: b.lastBaselineAnchor, constant: 6), names))
    r.record("less", summary(a.lastBaselineAnchor.constraint(lessThanOrEqualTo: b.firstBaselineAnchor), names))
    r.record("lessC", summary(a.topAnchor.constraint(lessThanOrEqualTo: b.topAnchor, constant: 0.5), names))
}
