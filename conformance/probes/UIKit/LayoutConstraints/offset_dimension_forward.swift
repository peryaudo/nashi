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
private func pin(_ view: UIView, _ parent: UIView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
    NSLayoutConstraint.activate([
        view.leftAnchor.constraint(equalTo: parent.leftAnchor, constant: x),
        view.topAnchor.constraint(equalTo: parent.topAnchor, constant: y),
        view.widthAnchor.constraint(equalToConstant: w),
        view.heightAnchor.constraint(equalToConstant: h)
    ])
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
func probe_UIKit_LayoutConstraints_offset_dimension_forward(_ r: Recorder) {
    let root = stage(400, 600)
    let a = box(root)
    let b = box(root)
    let c = box(root)
    pin(a, root, 20, 30, 40, 50)
    pin(b, root, 100, 130, 40, 50)
    let dx = a.rightAnchor.anchorWithOffset(to: b.leftAnchor)
    let dy = a.bottomAnchor.anchorWithOffset(to: b.topAnchor)
    let width = c.widthAnchor.constraint(equalTo: dx, multiplier: 1)
    let height = c.heightAnchor.constraint(equalTo: dy, multiplier: 1)
    NSLayoutConstraint.activate([width, height,
        c.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 1),
        c.topAnchor.constraint(equalTo: root.topAnchor, constant: 2)])
    root.layoutIfNeeded()
    r.record("frame", c.frame)
    let names: [(String, AnyObject)] = [("a", a), ("b", b), ("c", c), ("root", root)]
    r.record("widthData", summary(width, names))
    r.record("heightData", summary(height, names))
}
