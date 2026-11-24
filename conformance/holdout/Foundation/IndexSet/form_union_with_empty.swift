// SPDX-License-Identifier: Apache-2.0
// formUnion with an empty set changes nothing, and fills an empty receiver.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_union_with_empty(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.formUnion(IndexSet())
    r.record("unchanged", Array(s))
    var e = IndexSet()
    e.formUnion([4, 5])
    r.record("filled", Array(e))
}
