// SPDX-License-Identifier: Apache-2.0
// B5: an NSMutableArray of boxes cast to [Box] and back: whether the result is the very array.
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

func probe_Foundation_NSArray_b5_round_trip_mutable(_ r: Recorder) {
    let m = NSMutableArray(array: [Box(1), Box(2), Box(3)])
    let s = m as! [Box]
    let back = s as NSArray
    r.record("identical", back === m)
}
