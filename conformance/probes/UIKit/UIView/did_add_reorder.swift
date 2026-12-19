// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class ReentrantDidAddReorderLog { var entries: [[Int]] = [] }

@MainActor
private final class ReentrantDidAddReorder: UIView {
    var log: ReentrantDidAddReorderLog?
    weak var redirect: UIView?
    var onAdd: ((UIView) -> Void)?
    private func note(_ event: Int, _ argument: UIView? = nil) {
        log?.entries.append([tag, event, argument?.tag ?? -1, superview?.tag ?? -1] + subviews.map { $0.tag })
    }
    override func willMove(toSuperview newSuperview: UIView?) {
        note(1, newSuperview)
        super.willMove(toSuperview: newSuperview)
        if let destination = redirect {
            redirect = nil
            destination.addSubview(self)
        }
    }
    override func didMoveToSuperview() { super.didMoveToSuperview(); note(2) }
    override func willRemoveSubview(_ subview: UIView) {
        note(3, subview)
        super.willRemoveSubview(subview)
    }
    override func didAddSubview(_ subview: UIView) {
        super.didAddSubview(subview)
        note(4, subview)
        let action = onAdd
        onAdd = nil
        action?(subview)
        note(5, subview)
    }
}

@MainActor
func probe_UIKit_UIView_did_add_reorder(_ r: Recorder) {
    let log = ReentrantDidAddReorderLog()
    let a = ReentrantDidAddReorder(), b = ReentrantDidAddReorder(), c = ReentrantDidAddReorder()
    let child = ReentrantDidAddReorder(), sibling = ReentrantDidAddReorder()
    let views = [a, b, c, child, sibling]
    for (index, view) in views.enumerated() {
        view.tag = index + 1
        view.log = log
    }
    a.addSubview(child)
    b.addSubview(sibling)
    log.entries.removeAll()
    b.onAdd = { [weak b] in b?.sendSubviewToBack($0) }
    b.addSubview(child)
    r.record("events", log.entries)
    r.record("viewParents", views.map { $0.superview?.tag ?? -1 })
    r.record("viewChildren", views.map { $0.subviews.map { $0.tag } })
    r.record("layerChildren", views.map { view in
        (view.layer.sublayers ?? []).map { layer in
            views.first { $0.layer === layer }?.tag ?? -1
        }
    })
    r.record("layerParents", views.map { view in
        views.first { $0.layer === view.layer.superlayer }?.tag ?? -1
    })
}
