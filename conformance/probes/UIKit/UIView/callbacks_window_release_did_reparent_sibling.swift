// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class ReleaseLogDidWindowSibling {
    var entries: [[String]] = []
    var destinationAtMove: [String] = []
    var actionCount = 0
    var gettersAtMove: [String] = []
    var layersAtMove: [String] = []

    func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        if let window = view as? ReleaseWindowDidWindowSibling { return window.label }
        return (view as? ReleaseViewDidWindowSibling)?.label ?? "plain"
    }

    func note(_ view: UIView, _ event: String, _ argument: UIView? = nil) {
        entries.append([name(view), event, name(argument), name(view.superview), name(view.window)])
    }
}

@MainActor
private final class ReleaseViewDidWindowSibling: UIView {
    var label = "?"
    var log: ReleaseLogDidWindowSibling?
    var onDetach: (() -> Void)?

    private func runDetachAction() {
        guard let action = onDetach else { return }
        onDetach = nil
        action()
    }

    override func willMove(toSuperview newSuperview: UIView?) {
        log?.note(self, "willSuper", newSuperview)
        super.willMove(toSuperview: newSuperview)
    }
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        log?.note(self, "didSuper")
        if superview == nil { runDetachAction() }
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
private final class ReleaseWindowDidWindowSibling: UIWindow {
    var label = "?"
    var log: ReleaseLogDidWindowSibling?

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
func probe_UIKit_UIView_callbacks_window_release_did_reparent_sibling(_ r: Recorder) {
    let log = ReleaseLogDidWindowSibling()
    func make(_ label: String) -> ReleaseViewDidWindowSibling {
        let view = ReleaseViewDidWindowSibling()
        view.label = label
        view.log = log
        return view
    }
    let a = make("A"), b = make("B")
    let destination = ReleaseWindowDidWindowSibling(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
    destination.label = "destination"
    destination.log = log
    let existing = make("existing")
    destination.addSubview(existing)
    r.record("destinationBefore", destination.subviews.map { log.name($0) })

    r.record("destinationLayersBefore", (destination.layer.sublayers ?? []).map { layer in
        [a, b, existing].first { $0.layer === layer }?.label ?? "other"
    })

    weak var weakParent: ReleaseWindowDidWindowSibling?
    autoreleasepool {
        let parent = ReleaseWindowDidWindowSibling(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
        parent.label = "parent"
        parent.log = log
        weakParent = parent
        parent.addSubview(a)
        parent.addSubview(b)
        log.entries.removeAll()
        a.onDetach = {
            log.actionCount += 1
            destination.addSubview(b)
            log.destinationAtMove = destination.subviews.map { log.name($0) }
            log.gettersAtMove = [log.name(b.superview), log.name(b.window)]
            log.layersAtMove = (destination.layer.sublayers ?? []).map { layer in
                [b, existing].first { $0.layer === layer }?.label ?? "other"
            }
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
    r.record("gettersAtMove", log.gettersAtMove)
    r.record("layersAtMove", log.layersAtMove)
    r.record("windowsAfter", [log.name(a.window), log.name(b.window)])
    r.record("destinationAfter", destination.subviews.map { log.name($0) })
    r.record("destinationLayers", (destination.layer.sublayers ?? []).map { layer in
        [a, b, existing].first { $0.layer === layer }?.label ?? "other"
    })
}
