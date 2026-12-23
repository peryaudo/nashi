// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SizedView: UIView {
    var content = CGSize(width: 40, height: 20)
    override var intrinsicContentSize: CGSize { content }
}

@MainActor
private func sized(_ parent: UIView, _ width: CGFloat, _ height: CGFloat) -> SizedView {
    let view = SizedView(frame: .zero)
    view.content = CGSize(width: width, height: height)
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_intrinsic_size_with_corner_pins(_ r: Recorder) {
    let root = stage(300, 300)
    let a = sized(root, 70, 35)
    NSLayoutConstraint.activate([
        a.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 10),
        a.topAnchor.constraint(equalTo: root.topAnchor, constant: 20)])
    let plain = UIView()
    plain.translatesAutoresizingMaskIntoConstraints = false
    root.addSubview(plain)
    let partial = sized(root, UIView.noIntrinsicMetric, 25)
    NSLayoutConstraint.activate([
        plain.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 100),
        plain.topAnchor.constraint(equalTo: root.topAnchor, constant: 100),
        plain.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -50),
        plain.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -150),
        partial.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 10),
        partial.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -10),
        partial.topAnchor.constraint(equalTo: root.topAnchor, constant: 200)])
    let views: [(String, UIView)] = [("sized", a), ("plain", plain), ("noMetric", partial)]
    r.record("countsBeforeLayout", views.map { $0.1.constraints.count })
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    for (key, view) in views {
        let entries = view.constraints.sorted {
            ($0.firstAttribute.rawValue, $0.relation.rawValue) < ($1.firstAttribute.rawValue, $1.relation.rawValue)
        }
        r.record(key + "Entries", entries.map { c -> [String: Any] in
            return ["ownFirst": c.firstItem === view, "firstAttribute": c.firstAttribute.rawValue,
                    "hasSecond": c.secondItem != nil, "secondAttribute": c.secondAttribute.rawValue,
                    "relation": c.relation.rawValue, "multiplier": Double(c.multiplier),
                    "constant": Double(c.constant), "priority": Double(c.priority.rawValue)]
        })
    }
    r.record("constraints", [root.constraints.count, a.constraints.count])
}
