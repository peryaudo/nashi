// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
private final class NegativeInsertionLog {
    var events: [[String]] = []
}

@MainActor
private final class NegativeInsertionView: UIView {
    var log: NegativeInsertionLog?

    override func willMove(toSuperview newSuperview: UIView?) {
        log?.events.append(["willMove", String(newSuperview != nil), String(superview != nil)])
        super.willMove(toSuperview: newSuperview)
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        log?.events.append(["didMove", String(superview != nil)])
    }

    override func didAddSubview(_ subview: UIView) {
        super.didAddSubview(subview)
        log?.events.append(["didAdd", String(subview.superview === self)])
    }
}

@MainActor
func probe_UIKit_UIView_callbacks_insert_negative(_ r: Recorder) {
    let parent = NegativeInsertionView()
    let log = NegativeInsertionLog()
    parent.log = log
    for _ in 0..<4 {
        parent.addSubview(UIView())
    }
    let extra = NegativeInsertionView()
    extra.log = log
    log.events.removeAll()

    parent.insertSubview(extra, at: -1)

    r.record("events", log.events)
    r.record("superviewIsReceiver", extra.superview === parent)
    r.record("superviewIsNil", extra.superview == nil)
}
