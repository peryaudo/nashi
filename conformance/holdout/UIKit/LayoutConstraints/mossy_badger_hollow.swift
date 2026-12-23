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
func probe_UIKit_LayoutConstraints_mossy_badger_hollow(_ r: Recorder) {
    let root = stage(250, 250)
    let a = box(root)
    let g = UILayoutGuide()
    root.addLayoutGuide(g)
    let names: [(String, AnyObject)] = [("root", root), ("a", a), ("g", g)]
    r.record("guideY", summary(g.centerYAnchor.constraint(lessThanOrEqualTo: a.topAnchor, constant: 2), names))
    r.record("guideX", summary(a.trailingAnchor.constraint(greaterThanOrEqualTo: g.leadingAnchor, constant: 9), names))
    r.record("guideSize", summary(g.heightAnchor.constraint(equalTo: a.widthAnchor, multiplier: 4, constant: 2), names))
    r.record("baseline", summary(a.lastBaselineAnchor.constraint(equalTo: g.bottomAnchor), names))
    r.record("margin", summary(root.layoutMarginsGuide.widthAnchor.constraint(equalTo: a.widthAnchor), names))
    r.record("sameAnchor", [a.heightAnchor === a.heightAnchor, a.heightAnchor.isEqual(a.heightAnchor)])
    r.record("distinct", a.widthAnchor.constraint(equalToConstant: 3).isEqual(a.widthAnchor.constraint(equalToConstant: 3)))
}
