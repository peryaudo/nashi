// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class NestedArrivalOrder: UIView {
    var onMove: ((UIView) -> Void)?
    var calls = 0

    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        guard let newSuperview, let action = onMove else { return }
        onMove = nil
        calls += 1
        action(newSuperview)
    }
}

@MainActor
func probe_UIKit_UIView_nested_arrival_during_adoption(_ r: Recorder) {
    let parent = UIView()
    let a = UIView(), b = UIView(), c = UIView(), sibling = UIView()
    let incoming = NestedArrivalOrder()
    let children = [a, b, c, sibling, incoming]
    for (index, view) in children.enumerated() {
        view.tag = (index + 1) * 10
    }
    parent.addSubview(a)
    parent.addSubview(b)
    parent.addSubview(c)
    incoming.onMove = { destination in destination.addSubview(sibling) }
    parent.addSubview(incoming)

    r.record("moveActions", incoming.calls)
    r.record("views", parent.subviews.map { $0.tag })
    r.record("layers", (parent.layer.sublayers ?? []).map { layer in
        children.first { $0.layer === layer }?.tag ?? -1
    })
    r.record("viewMembership", children.map { $0.superview === parent })
    r.record("layerMembership", children.map { $0.layer.superlayer === parent.layer })
}
