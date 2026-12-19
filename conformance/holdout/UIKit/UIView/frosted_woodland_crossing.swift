// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class CallbackLogFrostedwoodlandcrossing { var entries: [[String]] = [] }

@MainActor
private final class WatchedViewFrostedwoodlandcrossing: UIView {
    var label = "?"
    var log: CallbackLogFrostedwoodlandcrossing?
    private func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        return (view as? WatchedViewFrostedwoodlandcrossing)?.label ?? (view is UIWindow ? "window" : "plain")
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

// Public sibling: callbacks_move_same_window
@MainActor
func probe_UIKit_UIView_frosted_woodland_crossing(_ r: Recorder) {
    let log = CallbackLogFrostedwoodlandcrossing()
    func make(_ label: String) -> WatchedViewFrostedwoodlandcrossing {
        let v = WatchedViewFrostedwoodlandcrossing()
        v.label = label
        v.log = log
        return v
    }
    let a = make("first"), b = make("second"), c = make("c"), d = make("d")
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    let w2 = UIWindow(frame: CGRect(x: 30,y: 40,width: 250,height: 350))
    w.addSubview(a); w.addSubview(b); a.addSubview(c)
    log.entries.removeAll()
    b.addSubview(c)
    r.record("events",log.entries)
}
