// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import ProbeKit

@MainActor
private final class ReleaseLogWillRemoveSibling {
    var entries: [[String]] = []
    var siblingsBefore: [String] = []
    var siblingsAfter: [String] = []
    var actionCount = 0
    var parentsBefore: [String] = []
    var parentsAtMove: [String] = []
    var layersBefore: [String] = []
    var layersAfter: [String] = []
    var layerParentsBefore: [String] = []
    var layerParentsAtMove: [String] = []

    func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        return (view as? ReleaseViewWillRemoveSibling)?.label ?? "plain"
    }

    func note(_ view: UIView, _ event: String, _ argument: UIView? = nil) {
        entries.append([name(view), event, name(argument), name(view.superview), name(view.window)])
    }
}

@MainActor
private final class ReleaseViewWillRemoveSibling: UIView {
    var label = "?"
    var log: ReleaseLogWillRemoveSibling?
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
func probe_UIKit_UIView_callbacks_parent_release_will_remove_sibling(_ r: Recorder) {
    let log = ReleaseLogWillRemoveSibling()
    func make(_ label: String) -> ReleaseViewWillRemoveSibling {
        let view = ReleaseViewWillRemoveSibling()
        view.label = label
        view.log = log
        return view
    }
    let a = make("A"), b = make("B")
    weak var weakParent: ReleaseViewWillRemoveSibling?
    autoreleasepool {
        let parent = make("parent")
        weakParent = parent
        parent.addSubview(a)
        parent.addSubview(b)
        let parentLayerID = ObjectIdentifier(parent.layer)
        log.entries.removeAll()
        a.onDetach = { [weak a] in
            log.actionCount += 1
            @MainActor
            func layerParent(_ view: UIView?) -> String {
                guard let layer = view?.layer.superlayer else { return "nil" }
                if ObjectIdentifier(layer) == parentLayerID { return "parent" }
                return "other"
            }
            log.layerParentsBefore = [layerParent(a), layerParent(b)]
            log.parentsBefore = [log.name(a?.superview), log.name(b.superview)]
            @MainActor
            func siblings() -> [String] {
                a?.superview?.subviews.map { log.name($0) } ?? []
            }
            @MainActor
            func layers() -> [String] {
                (a?.superview?.layer.sublayers ?? []).map { layer in
                    [a, b].compactMap { $0 }.first { $0.layer === layer }?.label ?? "other"
                }
            }
            log.siblingsBefore = siblings()
            log.layersBefore = layers()
            b.removeFromSuperview()
            log.layerParentsAtMove = [layerParent(a), layerParent(b)]
            log.parentsAtMove = [log.name(a?.superview), log.name(b.superview)]
            log.siblingsAfter = siblings()
            log.layersAfter = layers()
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
    r.record("siblingsBefore", log.siblingsBefore)
    r.record("siblingsAfter", log.siblingsAfter)
    r.record("layersBefore", log.layersBefore)
    r.record("layersAfter", log.layersAfter)
    r.record("layerParentsAfterNil", [a.layer.superlayer == nil, b.layer.superlayer == nil])
}
