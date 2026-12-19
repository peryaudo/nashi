// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class WillMoveRemovingSibling: UIView {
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
func probe_UIKit_UIView_will_move_remove_earlier_sibling(_ r: Recorder) {
    let parent = UIView()
    let earlier = UIView(), middle = UIView(), reference = UIView(), later = UIView()
    let incoming = WillMoveRemovingSibling()
    let children = [earlier, middle, reference, later, incoming]
    for (index, view) in children.enumerated() {
        view.tag = index + 1
    }
    for view in [earlier, middle, reference, later] {
        parent.addSubview(view)
    }
    incoming.onMove = { destination in
        if earlier.superview === destination {
            earlier.removeFromSuperview()
        }
    }
    parent.insertSubview(incoming, belowSubview: reference)

    r.record("moveActions", incoming.calls)
    r.record("views", parent.subviews.map { $0.tag })
    r.record("layers", (parent.layer.sublayers ?? []).map { layer in
        children.first { $0.layer === layer }?.tag ?? -1
    })
    r.record("viewMembership", children.map { $0.superview === parent })
    r.record("layerMembership", children.map { $0.layer.superlayer === parent.layer })
}
