// SPDX-License-Identifier: Apache-2.0
// E6: for-in over a set of three: the number of elements.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e6_for_in_three(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    var n = 0
    for _ in s { n += 1 }
    r.record("elements", n)
}
