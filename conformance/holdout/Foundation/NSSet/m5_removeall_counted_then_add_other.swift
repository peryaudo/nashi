// SPDX-License-Identifier: Apache-2.0
// M5: removeAllObjects() on a counted set holding z twice, then add(z) twice: the counter.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m5_removeall_counted_then_add_other(_ r: Recorder) {
    let c = cset(["z", "z"])
    c.removeAllObjects()
    c.add(str("z"))
    c.add(str("z"))
    r.record("count_for_z", c.count(for: "z"))
}
