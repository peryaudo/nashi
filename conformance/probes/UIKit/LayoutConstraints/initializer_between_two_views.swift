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
func probe_UIKit_LayoutConstraints_initializer_between_two_views(_ r: Recorder) {
    let root = stage(400, 600)
    let a = box(root)
    let b = box(root)
    let c = NSLayoutConstraint(item: a, attribute: .left, relatedBy: .greaterThanOrEqual, toItem: b,
                               attribute: .right, multiplier: 1, constant: 12)
    r.record("data", summary(c, [("a", a), ("b", b)]))
    r.record("identifier", c.identifier)
    r.record("shouldBeArchived", c.shouldBeArchived)
    r.record("firstAnchorEqual", c.firstAnchor.isEqual(a.leftAnchor))
    r.record("firstAnchorSame", c.firstAnchor === a.leftAnchor)
    if let second = c.secondAnchor {
        r.record("secondAnchor", [second.isEqual(b.rightAnchor), second === b.rightAnchor])
    } else {
        r.record("secondAnchor", "nil")
    }
}
