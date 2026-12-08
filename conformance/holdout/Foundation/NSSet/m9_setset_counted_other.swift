// SPDX-License-Identifier: Apache-2.0
// M9: setSet([y]) on a counted set holding y twice: the counter.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_m9_setset_counted_other(_ r: Recorder) {
    let c = cset(["y", "y"])
    c.setSet(["y"])
    r.record("count_for_y", c.count(for: "y"))
}
