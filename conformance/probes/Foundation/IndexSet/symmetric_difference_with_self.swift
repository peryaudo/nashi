// SPDX-License-Identifier: Apache-2.0
// symmetricDifference with itself is empty, with an empty set is the set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_symmetric_difference_with_self(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("withSelf", s.symmetricDifference(s).isEmpty)
    r.record("withEmpty", s.symmetricDifference(IndexSet()) == s)
}
