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
func probe_UIKit_LayoutConstraints_dimension_pair_family(_ r: Recorder) {
    let root = stage(400, 600)
    let a = box(root)
    let b = box(root)
    let names: [(String, AnyObject)] = [("a", a), ("b", b)]
    r.record("equalM", summary(a.widthAnchor.constraint(equalTo: b.heightAnchor, multiplier: 2), names))
    r.record("equalMC", summary(a.heightAnchor.constraint(equalTo: b.heightAnchor, multiplier: 0.5, constant: 8), names))
    r.record("greaterM", summary(a.widthAnchor.constraint(greaterThanOrEqualTo: b.widthAnchor, multiplier: 1.5), names))
    r.record("greaterMC", summary(a.widthAnchor.constraint(greaterThanOrEqualTo: b.widthAnchor, multiplier: 3, constant: -1), names))
    r.record("lessM", summary(a.heightAnchor.constraint(lessThanOrEqualTo: a.widthAnchor, multiplier: 0.25), names))
    r.record("lessMC", summary(a.heightAnchor.constraint(lessThanOrEqualTo: b.widthAnchor, multiplier: 1, constant: 4), names))
    r.record("plainEqual", summary(a.widthAnchor.constraint(equalTo: b.widthAnchor), names))
    r.record("plainEqualC", summary(a.widthAnchor.constraint(equalTo: b.widthAnchor, constant: 5), names))
}
