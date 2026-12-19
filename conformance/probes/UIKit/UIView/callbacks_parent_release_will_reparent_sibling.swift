// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class ReleaseLogWillReleaseSibling {
    var entries: [[String]] = []
    var destinationAtMove: [String] = []
    var actionCount = 0

    func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        return (view as? ReleaseViewWillReleaseSibling)?.label ?? "plain"
    }

    func note(_ view: UIView, _ event: String, _ argument: UIView? = nil) {
        entries.append([name(view), event, name(argument), name(view.superview), name(view.window)])
    }
}

@MainActor
private final class ReleaseViewWillReleaseSibling: UIView {
    var label = "?"
    var log: ReleaseLogWillReleaseSibling?
    var onDetach: (() -> Void)?

    private func runDetachAction() {
        guard let action = onDetach else { return }
        onDetach = nil
        action()
    }

    override func willMove(toSuperview newSuperview: UIView?) {
        log?.note(self, "willSuper", newSuperview)
        super.willMove(toSuperview: newSuperview)
        if newSuperview == nil { runDetachAction() }
    }
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        log?.note(self, "didSuper")
    }
    override func willMove(toWindow newWindow: UIWindow?) {
        log?.note(self, "willWindow", newWindow)
        super.willMove(toWindow: newWindow)
    }
    override func didMoveToWindow() {
        super.didMoveToWindow()
        log?.note(self, "didWindow")
    }
    override func willRemoveSubview(_ subview: UIView) {
        log?.note(self, "willRemove", subview)
        super.willRemoveSubview(subview)
    }
    override func didAddSubview(_ subview: UIView) {
        super.didAddSubview(subview)
        log?.note(self, "didAdd", subview)
    }
}

@MainActor
func probe_UIKit_UIView_callbacks_parent_release_will_reparent_sibling(_ r: Recorder) {
    let log = ReleaseLogWillReleaseSibling()
    func make(_ label: String) -> ReleaseViewWillReleaseSibling {
        let view = ReleaseViewWillReleaseSibling()
        view.label = label
        view.log = log
        return view
    }
    let a = make("A"), b = make("B")
    let destination = make("destination"), existing = make("existing")
    destination.addSubview(existing)
    r.record("destinationBefore", destination.subviews.map { log.name($0) })

    weak var weakParent: ReleaseViewWillReleaseSibling?
    autoreleasepool {
        let parent = make("parent")
        weakParent = parent
        parent.addSubview(a)
        parent.addSubview(b)
        log.entries.removeAll()
        a.onDetach = {
            log.actionCount += 1
            destination.addSubview(b)
            log.destinationAtMove = destination.subviews.map { log.name($0) }
        }
        withExtendedLifetime(parent) {}
    }

    r.record("released", weakParent == nil)
    r.record("actionCount", log.actionCount)
    r.record("events", log.entries)
    r.record("bEvents", log.entries.filter { $0.first == "B" })
    r.record("aSuperview", log.name(a.superview))
    r.record("bSuperview", log.name(b.superview))
    let layerParent = b.layer.superlayer
    r.record("bLayerParent", layerParent === destination.layer ? "destination" : (layerParent == nil ? "nil" : "other"))
    r.record("destinationAtMove", log.destinationAtMove)
    r.record("destinationAfter", destination.subviews.map { log.name($0) })
    r.record("destinationLayers", (destination.layer.sublayers ?? []).map { layer in
        [a, b, existing].first { $0.layer === layer }?.label ?? "other"
    })
}
