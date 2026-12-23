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
func probe_UIKit_LayoutConstraints_olive_shearwater_reef(_ r: Recorder) {
    let view = stage(130, 70)
    let guide = UILayoutGuide()
    view.addLayoutGuide(guide)
    let margins = view.layoutMarginsGuide
    let safe = view.safeAreaLayoutGuide
    let names: [(String, AnyObject)] = [("view", view), ("guide", guide), ("margins", margins), ("safe", safe)]
    r.record("custom", summary(guide.centerYAnchor.constraint(equalTo: safe.bottomAnchor), names))
    r.record("margin", summary(margins.trailingAnchor.constraint(equalTo: guide.leadingAnchor), names))
    r.record("top", summary(margins.topAnchor.constraint(equalTo: view.topAnchor), names))
    r.record("size", summary(safe.heightAnchor.constraint(equalToConstant: 1), names))
    r.record("count", view.layoutGuides.count)
}
