// SPDX-License-Identifier: Apache-2.0
// M15: removeObjects(in:) with equal, distinct boxes in the other array: the count.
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

func probe_Foundation_NSArray_m15_removeObjects_in_boxes(_ r: Recorder) {
    let m = NSMutableArray(array: [Box(1), Box(2), Box(3), Box(1)])
    m.removeObjects(in: [Box(1), Box(3)])
    r.record("count", m.count)
}
