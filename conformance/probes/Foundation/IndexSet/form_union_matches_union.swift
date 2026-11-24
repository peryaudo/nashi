// SPDX-License-Identifier: Apache-2.0
// formUnion gives what union returns.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_union_matches_union(_ r: Recorder) {
    let a: IndexSet = [1, 5, 6]
    let b = IndexSet(integersIn: 4..<10)
    var c = a
    c.formUnion(b)
    r.record("equal", c == a.union(b))
    r.record("members", Array(c))
}
