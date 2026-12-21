// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class ReleaseLogWillReparentSelf {
    var entries: [[String]] = []
    var destinationAtMove: [String] = []
    var actionCount = 0
    var parentsBefore: [String] = []
    var parentsAtMove: [String] = []
    var layersAtMove: [String] = []
    var layerParentsBefore: [String] = []
    var layerParentsAtMove: [String] = []

    func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        return (view as? ReleaseViewWillReparentSelf)?.label ?? "plain"
    }

    func note(_ view: UIView, _ event: String, _ argument: UIView? = nil) {
        entries.append([name(view), event, name(argument), name(view.superview), name(view.window)])
    }
}

@MainActor
private final class ReleaseViewWillReparentSelf: UIView {
    var label = "?"
    var log: ReleaseLogWillReparentSelf?
    var onDetach: (@MainActor () -> Void)?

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
func probe_UIKit_UIView_callbacks_parent_release_will_reparent_self(_ r: Recorder) {
    let log = ReleaseLogWillReparentSelf()
    func make(_ label: String) -> ReleaseViewWillReparentSelf {
        let view = ReleaseViewWillReparentSelf()
        view.label = label
        view.log = log
        return view
    }
    let a = make("A"), b = make("B")
    let destination = make("destination"), existing = make("existing")
    destination.addSubview(existing)
    r.record("destinationBefore", destination.subviews.map { log.name($0) })

    r.record("destinationLayersBefore", (destination.layer.sublayers ?? []).map { layer in
        [a, b, existing].first { $0.layer === layer }?.label ?? "other"
    })

    weak var weakParent: ReleaseViewWillReparentSelf?
    autoreleasepool {
        let parent = make("parent")
        weakParent = parent
        parent.addSubview(a)
        parent.addSubview(b)
        log.entries.removeAll()
        a.onDetach = { [weak a] in
            log.actionCount += 1
            @MainActor
            func layerParent(_ view: UIView?) -> String {
                guard let layer = view?.layer.superlayer else { return "nil" }
                if layer === destination.layer { return "destination" }
                return "other"
            }
            log.layerParentsBefore = [layerParent(a), layerParent(b)]
            log.parentsBefore = [log.name(a?.superview), log.name(b.superview)]
            if let a { destination.addSubview(a) }
            log.layerParentsAtMove = [layerParent(a), layerParent(b)]
            log.parentsAtMove = [log.name(a?.superview), log.name(b.superview)]
            log.layersAtMove = (destination.layer.sublayers ?? []).map { layer in
                [a, b, existing].compactMap { $0 }.first { $0.layer === layer }?.label ?? "other"
            }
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
    r.record("layerParentsBefore", log.layerParentsBefore)
    r.record("layerParentsAtMove", log.layerParentsAtMove)
    r.record("parentsBefore", log.parentsBefore)
    r.record("parentsAtMove", log.parentsAtMove)
    r.record("destinationLayersAtMove", log.layersAtMove)
    let aLayerParent = a.layer.superlayer
    r.record("aLayerParent", aLayerParent === destination.layer ? "destination" : (aLayerParent == nil ? "nil" : "other"))
    let layerParent = b.layer.superlayer
    r.record("bLayerParent", layerParent === destination.layer ? "destination" : (layerParent == nil ? "nil" : "other"))
    r.record("destinationAtMove", log.destinationAtMove)
    r.record("destinationAfter", destination.subviews.map { log.name($0) })
    r.record("destinationLayers", (destination.layer.sublayers ?? []).map { layer in
        [a, b, existing].first { $0.layer === layer }?.label ?? "other"
    })
}
