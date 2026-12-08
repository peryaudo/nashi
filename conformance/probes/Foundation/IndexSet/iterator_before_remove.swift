// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an iterator made before a removal iterates the set as it was.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_iterator_before_remove(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 6]
    var it = s.makeIterator()
    s.remove(integersIn: 1..<3)
    var out: [Int] = []
    while let value = it.next() { out.append(value) }
    r.record("iterated", out)
    r.record("set", Array(s))
}
