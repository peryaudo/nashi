// SPDX-License-Identifier: Apache-2.0
// M12: removeObject(identicalTo:) with a third equal box not in the array: the count.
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

func probe_Foundation_NSArray_m12_identical_absent(_ r: Recorder) {
    let x1 = Box(1)
    let x2 = Box(1)
    let x3 = Box(1)
    let m = NSMutableArray(array: [x1, x2, x1])
    m.removeObject(identicalTo: x3)
    r.record("count", m.count)
}
