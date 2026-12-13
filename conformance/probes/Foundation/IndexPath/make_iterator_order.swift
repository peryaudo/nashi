// SPDX-License-Identifier: Apache-2.0
// makeIterator walks nodes in order.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_make_iterator_order(_ r: Recorder) {
    let p: IndexPath = [3, 1, 2]
    var it = p.makeIterator()
    var out: [Int] = []
    while let v = it.next() { out.append(v) }
    r.record("visited", out)
    r.record("exhausted", it.next())
}
