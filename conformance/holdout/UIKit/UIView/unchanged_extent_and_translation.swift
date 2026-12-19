// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class ExtentTranslationLog {
    var entries: [String] = []
}

@MainActor
private final class ExtentTranslationView: UIView {
    var label = "?"
    var log: ExtentTranslationLog?
    override func layoutSubviews() {
        log?.entries.append(label)
        super.layoutSubviews()
    }
}

@MainActor
func probe_UIKit_UIView_unchanged_extent_and_translation(_ r: Recorder) {
    let parent = ExtentTranslationView(frame: CGRect(x: 17, y: 29, width: 80, height: 130))
    let child = ExtentTranslationView(frame: CGRect(x: 4, y: 5, width: 30, height: 40))
    let log = ExtentTranslationLog()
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
        parent.frame = CGRect(x: -12, y: 23, width: 80, height: 130)
    }
    step("frameSize") {
        parent.frame = CGRect(x: -12, y: 23, width: 70, height: 95)
    }
}
