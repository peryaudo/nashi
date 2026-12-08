// SPDX-License-Identifier: Apache-2.0
// G7: remove(_:in:) over (1, 3) with a Box of v 2 on Box 1, Box 2, Box 3, Box 2: the remaining tags and the isEqual(_:) calls the searched box and each element got.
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

func probe_Foundation_NSArray_g7_remove_in_receiver(_ r: Recorder) {
    let boxes = [Box(1, tag: 10), Box(2, tag: 11), Box(3, tag: 12), Box(2, tag: 13)]
    let a = NSMutableArray(array: boxes)
    let probe = Box(2, tag: 99)
    a.remove(probe, in: NSRange(location: 1, length: 3))
    r.record("remaining_tags", a.map { ($0 as! Box).tag })
    r.record("searched_calls", probe.eqCalls)
    r.record("element_calls", boxes.map { $0.eqCalls })
}
