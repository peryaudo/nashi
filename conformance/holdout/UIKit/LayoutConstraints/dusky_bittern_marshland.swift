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
func probe_UIKit_LayoutConstraints_dusky_bittern_marshland(_ r: Recorder) {
    let root = stage(230, 190)
    root.layoutMargins = UIEdgeInsets(top: 17, left: 6, bottom: 2, right: 31)
    let a = box(root)
    func make(_ own: NSLayoutConstraint.Attribute, _ other: NSLayoutConstraint.Attribute, _ constant: CGFloat) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: a, attribute: own, relatedBy: .equal, toItem: root,
                                  attribute: other, multiplier: 1, constant: constant)
    }
    let list = [make(.trailing, .trailingMargin, -2), make(.bottom, .bottomMargin, -3),
                make(.leading, .centerXWithinMargins, 0), make(.top, .centerYWithinMargins, 4)]
    NSLayoutConstraint.activate(list)
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    r.record("data", list.map { summary($0, [("root", root), ("a", a)]) })
}
