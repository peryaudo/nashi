// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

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
func probe_UIKit_LayoutConstraints_guide_anchor_items(_ r: Recorder) {
    let view = stage(100, 100)
    let guide = UILayoutGuide()
    view.addLayoutGuide(guide)
    let safe = view.safeAreaLayoutGuide
    let margins = view.layoutMarginsGuide
    let names: [(String, AnyObject)] = [("view", view), ("guide", guide), ("safe", safe), ("margins", margins)]
    r.record("customX", summary(guide.leftAnchor.constraint(equalTo: view.leftAnchor), names))
    r.record("customD", summary(guide.widthAnchor.constraint(equalToConstant: 5), names))
    r.record("safeY", summary(safe.topAnchor.constraint(equalTo: view.topAnchor), names))
    r.record("marginsX", summary(margins.leftAnchor.constraint(equalTo: view.leftAnchor), names))
    r.record("marginsY", summary(margins.bottomAnchor.constraint(equalTo: view.bottomAnchor), names))
    r.record("marginsSecond", summary(view.centerXAnchor.constraint(equalTo: margins.centerXAnchor), names))
}
