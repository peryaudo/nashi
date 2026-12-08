// SPDX-License-Identifier: Apache-2.0
// K7: whether for x in s builds on an NSSet with x of type Any; the number of elements.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k7_for_in(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    var n = 0
    for x in s {
        let y: Any = x
        _ = y
        n += 1
    }
    r.record("elements", n)
}
