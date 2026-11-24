// SPDX-License-Identifier: Apache-2.0
// SetAlgebra's isDisjoint on index sets.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_setalgebra_is_disjoint(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("gapOnly", s.isDisjoint(with: [5, 6, 10]))
    r.record("sharesOne", s.isDisjoint(with: [6, 7]))
}
