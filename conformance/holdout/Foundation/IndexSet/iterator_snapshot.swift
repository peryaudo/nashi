// SPDX-License-Identifier: Apache-2.0
// An iterator made before a mutation iterates the set as it was.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_iterator_snapshot(_ r: Recorder) {
    var s: IndexSet = [2, 4]
    var it = s.makeIterator()
    s.insert(0)
    s.insert(3)
    var out: [Int] = []
    while let value = it.next() { out.append(value) }
    r.record("iterated", out)
    r.record("set", Array(s))
}
