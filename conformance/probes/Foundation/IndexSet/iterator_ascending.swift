// SPDX-License-Identifier: Apache-2.0
// The iterator gives the members in ascending order whatever the insertion order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_iterator_ascending(_ r: Recorder) {
    var s = IndexSet()
    for i in [9, 2, 7, 3] { s.insert(i) }
    var it = s.makeIterator()
    var out: [Int] = []
    while let value = it.next() { out.append(value) }
    r.record("members", out)
}
