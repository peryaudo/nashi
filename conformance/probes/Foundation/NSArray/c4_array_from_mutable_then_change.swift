// SPDX-License-Identifier: Apache-2.0
// C4: NSArray(array:) from an NSMutableArray that then gets a fourth element: the new array's count afterwards.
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

func probe_Foundation_NSArray_c4_array_from_mutable_then_change(_ r: Recorder) {
    let m = NSMutableArray(array: [Box(1), Box(2), Box(3)])
    let a = NSArray(array: m)
    m.add(Box(4))
    r.record("count", a.count)
}
