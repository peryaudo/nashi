// SPDX-License-Identifier: Apache-2.0
// E7: underestimatedCount of a counted set holding x twice, y and z once.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_e7_underestimated_counted_other(_ r: Recorder) {
    r.record("value", cset(["x", "x", "y", "z"]).underestimatedCount)
}
