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
func probe_UIKit_LayoutConstraints_margin_attributes_in_the_initializer(_ r: Recorder) {
    let root = stage(200, 160)
    root.layoutMargins = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    let a = box(root)
    let b = box(root)
    func make(_ view: UIView, _ own: NSLayoutConstraint.Attribute, _ other: NSLayoutConstraint.Attribute) -> NSLayoutConstraint {
        return NSLayoutConstraint(item: view, attribute: own, relatedBy: .equal, toItem: root,
                                  attribute: other, multiplier: 1, constant: 0)
    }
    let left = make(a, .left, .leftMargin)
    let top = make(a, .top, .topMargin)
    let right = make(a, .right, .rightMargin)
    let bottom = make(a, .bottom, .bottomMargin)
    NSLayoutConstraint.activate([left, top, right, bottom,
        make(b, .centerX, .centerXWithinMargins), make(b, .centerY, .centerYWithinMargins),
        b.widthAnchor.constraint(equalToConstant: 20),
        b.heightAnchor.constraint(equalToConstant: 20)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
    let names: [(String, AnyObject)] = [("root", root), ("a", a)]
    r.record("left", summary(left, names))
    r.record("bottom", summary(bottom, names))
}
