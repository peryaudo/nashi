// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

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
func probe_UIKit_LayoutConstraints_view_anchor_items_and_attributes(_ r: Recorder) {
    let view = UIView()
    let peer = UIView()
    let names: [(String, AnyObject)] = [("view", view)]
    let x: [(String, NSLayoutXAxisAnchor)] = [
        ("left", view.leftAnchor), ("right", view.rightAnchor), ("leading", view.leadingAnchor),
        ("trailing", view.trailingAnchor), ("centerX", view.centerXAnchor)
    ]
    let y: [(String, NSLayoutYAxisAnchor)] = [
        ("top", view.topAnchor), ("bottom", view.bottomAnchor), ("centerY", view.centerYAnchor),
        ("firstBaseline", view.firstBaselineAnchor), ("lastBaseline", view.lastBaselineAnchor)
    ]
    let d: [(String, NSLayoutDimension)] = [("width", view.widthAnchor), ("height", view.heightAnchor)]
    let peerX = [peer.leftAnchor, peer.rightAnchor, peer.leadingAnchor, peer.trailingAnchor, peer.centerXAnchor]
    let peerY = [peer.topAnchor, peer.bottomAnchor, peer.centerYAnchor, peer.firstBaselineAnchor, peer.lastBaselineAnchor]
    for (index, (key, anchor)) in x.enumerated() {
        let c = anchor.constraint(equalTo: peerX[index])
        r.record(key, [c.firstItem === view ? "view" : "other", String(c.firstAttribute.rawValue)])
    }
    for (index, (key, anchor)) in y.enumerated() {
        let c = anchor.constraint(equalTo: peerY[index])
        r.record(key, [c.firstItem === view ? "view" : "other", String(c.firstAttribute.rawValue)])
    }
    for (key, anchor) in d {
        r.record(key, summary(anchor.constraint(equalToConstant: 1), names))
    }
}
