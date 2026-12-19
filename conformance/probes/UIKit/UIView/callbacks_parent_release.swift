// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class CallbackLogCallbacksparentrelease { var entries: [[String]] = [] }

@MainActor
private final class WatchedViewCallbacksparentrelease: UIView {
    var label = "?"
    var log: CallbackLogCallbacksparentrelease?
    private func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        return (view as? WatchedViewCallbacksparentrelease)?.label ?? (view is UIWindow ? "window" : "plain")
    }
    private func note(_ event: String, _ argument: UIView? = nil) {
        log?.entries.append([label,event,name(argument),name(superview),name(window)] + (superview?.subviews.map { name($0) } ?? []))
    }
    override func didAddSubview(_ subview: UIView) { super.didAddSubview(subview); note("didAdd",subview) }
    override func willRemoveSubview(_ subview: UIView) { note("willRemove",subview); super.willRemoveSubview(subview) }
    override func willMove(toSuperview newSuperview: UIView?) { note("willSuper",newSuperview); super.willMove(toSuperview:newSuperview) }
    override func didMoveToSuperview() { super.didMoveToSuperview(); note("didSuper") }
    override func willMove(toWindow newWindow: UIWindow?) { note("willWindow",newWindow); super.willMove(toWindow:newWindow) }
    override func didMoveToWindow() { super.didMoveToWindow(); note("didWindow") }
}

@MainActor
func probe_UIKit_UIView_callbacks_parent_release(_ r: Recorder) {
    let log = CallbackLogCallbacksparentrelease()
    let child = WatchedViewCallbacksparentrelease()
    child.label = "child"
    child.log = log
    weak var weakParent: WatchedViewCallbacksparentrelease?
    autoreleasepool {
        let parent = WatchedViewCallbacksparentrelease()
        weakParent = parent
        parent.label = "parent"
        parent.log = log
        parent.addSubview(child)
        log.entries.removeAll()
    }
    r.record("released",weakParent == nil)
    r.record("parentNil",child.superview == nil)
    r.record("events",log.entries)
}
