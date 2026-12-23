// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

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
func probe_UIKit_LayoutConstraints_sable_whimbrel_sandbar(_ r: Recorder) {
    let a = UIView()
    let b = UIView()
    let names: [(String, AnyObject)] = [("a", a), ("b", b)]
    r.record("one", summary(a.heightAnchor.constraint(lessThanOrEqualToConstant: 72), names))
    r.record("two", summary(b.widthAnchor.constraint(greaterThanOrEqualToConstant: 6.5), names))
    r.record("three", summary(b.heightAnchor.constraint(lessThanOrEqualTo: a.heightAnchor, multiplier: 5, constant: 7), names))
    r.record("four", summary(a.widthAnchor.constraint(greaterThanOrEqualTo: b.heightAnchor, multiplier: 0.1), names))
    r.record("five", summary(a.centerYAnchor.constraint(equalTo: b.topAnchor, constant: -13), names))
}
