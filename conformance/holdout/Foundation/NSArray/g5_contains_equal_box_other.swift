// SPDX-License-Identifier: Apache-2.0
// G5: contains(_:) with a box equal to the first of three elements and distinct from it.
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

func probe_Foundation_NSArray_g5_contains_equal_box_other(_ r: Recorder) {
    let a = NSArray(array: [Box(7), Box(8), Box(9)])
    let probe = Box(7)
    r.record("contains", a.contains(probe))
}
