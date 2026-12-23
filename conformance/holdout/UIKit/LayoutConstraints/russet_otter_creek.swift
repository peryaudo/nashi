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
func probe_UIKit_LayoutConstraints_russet_otter_creek(_ r: Recorder) {
    let root = stage(250, 250)
    let a = box(root)
    let b = box(root)
    let c = NSLayoutConstraint(item: a, attribute: .bottom, relatedBy: .lessThanOrEqual, toItem: b,
                               attribute: .top, multiplier: 1, constant: -6)
    let d = NSLayoutConstraint(item: b, attribute: .height, relatedBy: .equal, toItem: nil,
                               attribute: .notAnAttribute, multiplier: 1, constant: 18)
    r.record("pair", summary(c, [("a", a), ("b", b)]))
    r.record("single", summary(d, [("a", a), ("b", b)]))
    r.record("secondAnchors", [c.secondAnchor == nil, d.secondAnchor == nil])
    r.record("identifiers", [c.identifier == nil, d.shouldBeArchived])
}
