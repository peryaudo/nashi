// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class LayerMoveLog {
    var entries: [[Int]] = []
}

@MainActor
private final class LayerMoveView: UIView {
    var log: LayerMoveLog?
    private func note(_ event: Int, _ argument: UIView? = nil) {
        log?.entries.append([tag, event, argument?.tag ?? -1, superview?.tag ?? -1, window?.tag ?? -1])
    }
    override func willMove(toSuperview newSuperview: UIView?) {
        note(1, newSuperview)
        super.willMove(toSuperview: newSuperview)
    }
    override func didMoveToSuperview() { super.didMoveToSuperview(); note(2) }
    override func willMove(toWindow newWindow: UIWindow?) {
        note(3, newWindow)
        super.willMove(toWindow: newWindow)
    }
    override func didMoveToWindow() { super.didMoveToWindow(); note(4) }
    override func willRemoveSubview(_ subview: UIView) {
        note(5, subview)
        super.willRemoveSubview(subview)
    }
    override func didAddSubview(_ subview: UIView) {
        super.didAddSubview(subview)
        note(6, subview)
    }
}

@MainActor
func probe_UIKit_UIView_layer_direct_reparent(_ r: Recorder) {
    let log = LayerMoveLog()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
    window.tag = 1
    let a = LayerMoveView(), b = LayerMoveView()
    a.tag = 2; b.tag = 3
    a.log = log; b.log = log
    window.addSubview(a)
    let bare = CALayer()
    b.layer.addSublayer(bare)
    let child = LayerMoveView()
    child.tag = 4
    child.log = log
    a.addSubview(child)
    let childLayer = child.layer
    func record(_ stage: String) {
        autoreleasepool {
            r.record(stage + "viewParent", child.superview?.tag ?? -1)
            r.record(stage + "window", child.window?.tag ?? -1)
            r.record(stage + "aViews", a.subviews.map { $0.tag })
            r.record(stage + "bViews", b.subviews.map { $0.tag })
            let layers = [a.layer, b.layer, bare]
            r.record(stage + "layerParent", layers.firstIndex { $0 === childLayer.superlayer } ?? -1)
            r.record(stage + "layerMembership", layers.map { $0.sublayers?.contains { $0 === childLayer } ?? false })
            r.record(stage + "events", log.entries)
        }
        log.entries.removeAll()
    }
    record("initial")
    autoreleasepool { b.layer.addSublayer(childLayer) }
    record("direct")
    autoreleasepool { bare.addSublayer(childLayer) }
    record("bare")
    autoreleasepool { a.layer.addSublayer(childLayer) }
    record("return")
    autoreleasepool { childLayer.removeFromSuperlayer() }
    record("removed")
    withExtendedLifetime(window) {}
}
