// SPDX-License-Identifier: Apache-2.0
// SetAlgebra's subset and superset tests on index sets.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_setalgebra_subset_superset(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let part: IndexSet = [2, 3, 7]
    r.record("isSubset", part.isSubset(of: s))
    r.record("isSuperset", s.isSuperset(of: part))
    r.record("reverseSubset", s.isSubset(of: part))
    r.record("strictSubsetOfSelf", s.isStrictSubset(of: s))
}
