// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of two arrays of three equal, distinct boxes.
import Foundation
import ProbeKit

/// An object of the probe's own: equal to another Box with the same v, whatever its tag; it counts the isEqual(_:) calls it receives.
private final class Box: NSObject {
    let v: Int
    let tag: Int
    var eqCalls = 0
    init(_ v: Int, tag: Int = 0) {
        self.v = v
        self.tag = tag
    }
    override func isEqual(_ object: Any?) -> Bool {
        eqCalls += 1
        guard let other = object as? Box else { return false }
        return other.v == v
    }
    override var hash: Int { v }
}

func probe_Foundation_NSArray_q1_equal_boxes_other(_ r: Recorder) {
    let a = NSArray(array: [Box(5), Box(6), Box(7)])
    r.record("equal", a.isEqual(to: [Box(5), Box(6), Box(7)]))
}
