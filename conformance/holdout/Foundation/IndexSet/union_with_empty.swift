// SPDX-License-Identifier: Apache-2.0
// union with an empty set, on either side, is the other set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_union_with_empty(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("right", s.union(IndexSet()) == s)
    r.record("left", IndexSet().union(s) == s)
    r.record("both", IndexSet().union(IndexSet()).isEmpty)
}
