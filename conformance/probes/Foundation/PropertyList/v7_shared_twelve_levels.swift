// SPDX-License-Identifier: Apache-2.0
// V7: one container held 3 times by another, 12 levels, no cycle: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v7_shared_twelve_levels(_ r: Recorder) {
    var level: NSArray = NSArray(array: ["a", "b", "c"])
    for _ in 1..<12 {
        var next: [Any] = []
        for _ in 0..<3 { next.append(level) }
        level = NSArray(array: next)
    }
    let v: Any = level
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
