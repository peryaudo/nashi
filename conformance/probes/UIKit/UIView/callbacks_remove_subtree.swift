// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class CallbackLogCallbacksremovesubtree { var entries: [[String]] = [] }

@MainActor
private final class WatchedViewCallbacksremovesubtree: UIView {
    var label = "?"
    var log: CallbackLogCallbacksremovesubtree?
    private func name(_ view: UIView?) -> String {
        guard let view else { return "nil" }
        return (view as? WatchedViewCallbacksremovesubtree)?.label ?? (view is UIWindow ? "window" : "plain")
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
func probe_UIKit_UIView_callbacks_remove_subtree(_ r: Recorder) {
    let log = CallbackLogCallbacksremovesubtree()
    func make(_ label: String) -> WatchedViewCallbacksremovesubtree {
        let v = WatchedViewCallbacksremovesubtree()
        v.label = label
        v.log = log
        return v
    }
    let a = make("a"), b = make("b"), c = make("c"), d = make("d")
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    let w2 = UIWindow(frame: CGRect(x: 30,y: 40,width: 250,height: 350))
    w.addSubview(a); a.addSubview(b); b.addSubview(c)
    log.entries.removeAll()
    b.removeFromSuperview()
    r.record("events",log.entries)
}
