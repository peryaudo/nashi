// SPDX-License-Identifier: Apache-2.0
// M8: remove(_:) with a box equal to two elements and distinct from both: the count.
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

func probe_Foundation_NSArray_m8_remove_boxes(_ r: Recorder) {
    let m = NSMutableArray(array: [Box(1), Box(2), Box(1)])
    m.remove(Box(1))
    r.record("count", m.count)
}
