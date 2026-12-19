// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class ScheduledWorkLog {
    var entries: [Int] = []
}

@MainActor
private final class ScheduledWorkView: UIView {
    var log: ScheduledWorkLog?
    override func layoutSubviews() {
        log?.entries.append(tag)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_scheduled_work_sequence(_ r: Recorder) {
    let log = ScheduledWorkLog()
    let parent = ScheduledWorkView(frame: CGRect(x: 0, y: 0, width: 140, height: 90))
    let child = ScheduledWorkView(frame: CGRect(x: 10, y: 20, width: 30, height: 40))
    parent.tag = 1; child.tag = 2
    parent.log = log; child.log = log
    parent.addSubview(child)
    func step(_ name: String, _ work: () -> Void) {
        log.entries.removeAll()
        work()
        r.record(name, log.entries)
    }
    step("first") { parent.layoutIfNeeded() }
    step("second") { parent.layoutIfNeeded() }
    step("explicit") { parent.setNeedsLayout(); parent.layoutIfNeeded() }
    step("repeatExplicit") { parent.layoutIfNeeded() }
    step("origin") { parent.bounds.origin = CGPoint(x: -4, y: 7); parent.layoutIfNeeded() }
    step("size") { parent.bounds.size = CGSize(width: 160, height: 110); parent.layoutIfNeeded() }
    step("childOnly") { child.setNeedsLayout(); parent.layoutIfNeeded() }
    step("both") { child.setNeedsLayout(); parent.setNeedsLayout(); parent.layoutIfNeeded() }
    step("repeatBoth") { parent.layoutIfNeeded(); child.layoutIfNeeded() }
}
