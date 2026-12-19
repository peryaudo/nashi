// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class HierarchyInvalidationLog {
    var entries: [String] = []
}

@MainActor
private final class HierarchyInvalidationView: UIView {
    var label = "?"
    var log: HierarchyInvalidationLog?
    override func layoutSubviews() {
        log?.entries.append(label)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_layout_hierarchy_invalidation(_ r: Recorder) {
    let log = HierarchyInvalidationLog()
    func make(_ label: String) -> HierarchyInvalidationView {
        let view = HierarchyInvalidationView(frame: CGRect(x: 0, y: 0, width: 40, height: 50))
        view.label = label
        view.log = log
        return view
    }
    let parent = make("parent")
    let a = make("a"), b = make("b"), c = make("c")
    parent.addSubview(a)
    parent.addSubview(b)
    parent.layoutIfNeeded()
    // Drain c's own initial layout independently of adding it to parent.
    c.layoutIfNeeded()
    func step(_ name: String, _ work: () -> Void) {
        log.entries.removeAll()
        work()
        r.record(name + "Immediate", log.entries)
        log.entries.removeAll()
        parent.layoutIfNeeded()
        r.record(name + "Layout", log.entries)
        r.record(name + "Order", parent.subviews.map { ($0 as? HierarchyInvalidationView)?.label ?? "?" })
        log.entries.removeAll()
        parent.layoutIfNeeded()
        r.record(name + "Repeat", log.entries)
    }
    step("add") { parent.addSubview(c) }
    step("readd") { parent.addSubview(a) }
    step("alreadyFront") { parent.addSubview(a) }
    step("insertExisting") { parent.insertSubview(a, at: 0) }
    step("front") { parent.bringSubviewToFront(a) }
    step("back") { parent.sendSubviewToBack(a) }
    step("exchange") { parent.exchangeSubview(at: 0, withSubviewAt: 2) }
    step("remove") { b.removeFromSuperview() }
}
