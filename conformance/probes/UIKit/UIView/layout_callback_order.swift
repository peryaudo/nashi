// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class LayoutOrderLog {
    var entries: [Int] = []
}

@MainActor
private final class LayoutOrderView: UIView {
    var log: LayoutOrderLog?
    override func layoutSubviews() {
        log?.entries.append(tag)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_layout_callback_order(_ r: Recorder) {
    let log = LayoutOrderLog()
    let parent = LayoutOrderView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = LayoutOrderView(frame: CGRect(x: 10, y: 20, width: 30, height: 40))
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
    step("origin") { parent.bounds.origin = CGPoint(x: 3, y: 5); parent.layoutIfNeeded() }
    step("size") { parent.bounds.size = CGSize(width: 120, height: 130); parent.layoutIfNeeded() }
    step("childOnly") { child.setNeedsLayout(); parent.layoutIfNeeded() }
    step("both") { child.setNeedsLayout(); parent.setNeedsLayout(); parent.layoutIfNeeded() }
    step("repeatBoth") { parent.layoutIfNeeded(); child.layoutIfNeeded() }
}
