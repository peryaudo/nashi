// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class GeometryInvalidationLog {
    var entries: [String] = []
}

@MainActor
private final class GeometryInvalidationView: UIView {
    var label = "?"
    var log: GeometryInvalidationLog?
    override func layoutSubviews() {
        log?.entries.append(label)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_layout_geometry_invalidation(_ r: Recorder) {
    let parent = GeometryInvalidationView(frame: CGRect(x: 10, y: 20, width: 100, height: 120))
    let child = GeometryInvalidationView(frame: CGRect(x: 4, y: 5, width: 30, height: 40))
    let log = GeometryInvalidationLog()
    parent.label = "parent"
    child.label = "child"
    parent.log = log
    child.log = log
    parent.addSubview(child)
    parent.layoutIfNeeded()
    func step(_ name: String, _ work: () -> Void) {
        log.entries.removeAll()
        work()
        r.record(name + "Immediate", log.entries)
        log.entries.removeAll()
        parent.layoutIfNeeded()
        r.record(name + "Layout", log.entries)
        log.entries.removeAll()
        parent.layoutIfNeeded()
        r.record(name + "Repeat", log.entries)
    }
    step("equalBounds") {
        let bounds = parent.bounds
        parent.bounds = bounds
    }
    step("frameOrigin") {
        parent.frame = CGRect(x: 30, y: 40, width: 100, height: 120)
    }
    step("frameSize") {
        parent.frame = CGRect(x: 30, y: 40, width: 150, height: 180)
    }
}
