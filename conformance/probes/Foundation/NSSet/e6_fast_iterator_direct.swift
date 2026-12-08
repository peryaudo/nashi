// SPDX-License-Identifier: Apache-2.0
// E6: NSFastEnumerationIterator(s) made directly: the number of elements.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e6_fast_iterator_direct(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    var it = NSFastEnumerationIterator(s)
    var n = 0
    while it.next() != nil { n += 1 }
    r.record("elements", n)
}
