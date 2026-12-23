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
func probe_UIKit_LayoutConstraints_leading_and_trailing_margin_attributes(_ r: Recorder) {
    let root = stage(200, 160)
    root.layoutMargins = UIEdgeInsets(top: 4, left: 9, bottom: 4, right: 27)
    let a = box(root)
    let leading = NSLayoutConstraint(item: a, attribute: .leading, relatedBy: .equal, toItem: root,
                                     attribute: .leadingMargin, multiplier: 1, constant: 0)
    let trailing = NSLayoutConstraint(item: a, attribute: .trailing, relatedBy: .equal, toItem: root,
                                      attribute: .trailingMargin, multiplier: 1, constant: 0)
    NSLayoutConstraint.activate([leading, trailing,
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 20)])
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    r.record("leading", summary(leading, [("root", root), ("a", a)]))
}
