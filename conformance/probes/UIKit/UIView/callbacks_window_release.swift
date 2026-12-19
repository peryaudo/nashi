// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class WindowReleaseLog {
    var entries: [[String]] = []

    func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        if view is UIWindow { return "window" }
        return (view as? WindowReleaseView)?.label ?? "plain"
    }

    func note(_ receiver: UIView, _ event: String, _ argument: UIView? = nil) {
        entries.append([
            name(receiver), event, name(argument), name(receiver.superview), name(receiver.window)
        ] + (receiver.superview?.subviews.map { name($0) } ?? []))
    }
}

@MainActor
private final class WindowReleaseView: UIView {
    var label = "?"
    var log: WindowReleaseLog?

    override func didAddSubview(_ subview: UIView) {
        super.didAddSubview(subview)
        log?.note(self, "didAdd", subview)
    }
    override func willRemoveSubview(_ subview: UIView) {
        log?.note(self, "willRemove", subview)
        super.willRemoveSubview(subview)
    }
    override func willMove(toSuperview newSuperview: UIView?) {
        log?.note(self, "willSuper", newSuperview)
        super.willMove(toSuperview: newSuperview)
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
}

@MainActor
private final class WatchedReleaseWindow: UIWindow {
    var log: WindowReleaseLog?

    override func didAddSubview(_ subview: UIView) {
        super.didAddSubview(subview)
        log?.note(self, "didAdd", subview)
    }
    override func willRemoveSubview(_ subview: UIView) {
        log?.note(self, "willRemove", subview)
        super.willRemoveSubview(subview)
    }
    override func willMove(toSuperview newSuperview: UIView?) {
        log?.note(self, "willSuper", newSuperview)
        super.willMove(toSuperview: newSuperview)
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
}

@MainActor
func probe_UIKit_UIView_callbacks_window_release(_ r: Recorder) {
    let log = WindowReleaseLog()
    let child = WindowReleaseView()
    let grandchild = WindowReleaseView()
    child.label = "child"
    grandchild.label = "grandchild"
    child.log = log
    grandchild.log = log
    child.addSubview(grandchild)
    weak var weakWindow: WatchedReleaseWindow?
    autoreleasepool {
        let window = WatchedReleaseWindow(frame: CGRect(x: 10, y: 20, width: 200, height: 300))
        weakWindow = window
        window.log = log
        window.addSubview(child)
        r.record("windowsBefore", [child.window === window, grandchild.window === window])
        log.entries.removeAll()
    }
    r.record("released", weakWindow == nil)
    r.record("events", log.entries)
    r.record("parentsAfter", [log.name(child.superview), log.name(grandchild.superview)])
    r.record("windowsAfter", [log.name(child.window), log.name(grandchild.window)])
    r.record("childrenAfter", child.subviews.map { log.name($0) })
}
