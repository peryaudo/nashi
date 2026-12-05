// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash equals count for an empty array, three boxes and 100 numbers.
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

func probe_Foundation_NSArray_q4_hash_is_count(_ r: Recorder) {
    let empty = NSArray()
    let boxes = NSArray(array: [Box(1), Box(2), Box(3)])
    let hundred = NSArray(array: Array(0..<100))
    r.record("empty", empty.hash == empty.count)
    r.record("boxes", boxes.hash == boxes.count)
    r.record("hundred", hundred.hash == hundred.count)
}
