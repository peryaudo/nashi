// SPDX-License-Identifier: Apache-2.0
// E9: objects(passingTest:) on a counted set holding s twice and t once: calls and count.
import Foundation
import ProbeKit

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_e9_passing_counted_other(_ r: Recorder) {
    let c = cset(["s", "s", "t"])
    var calls = 0
    let o = c.objects(passingTest: { _, _ in
        calls += 1
        return true
    })
    r.record("calls", calls)
    r.record("count", o.count)
}
