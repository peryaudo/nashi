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
func probe_UIKit_LayoutConstraints_dimension_constant_family(_ r: Recorder) {
    let view = UIView()
    let names: [(String, AnyObject)] = [("view", view)]
    let equal = view.widthAnchor.constraint(equalToConstant: 33)
    r.record("equal", summary(equal, names))
    r.record("greater", summary(view.heightAnchor.constraint(greaterThanOrEqualToConstant: -2), names))
    r.record("less", summary(view.widthAnchor.constraint(lessThanOrEqualToConstant: 0), names))
    r.record("secondAnchorNil", equal.secondAnchor == nil)
    r.record("shouldBeArchived", equal.shouldBeArchived)
    r.record("identifier", equal.identifier)
}
