// SPDX-License-Identifier: Apache-2.0
// SetAlgebra's subtracting on index sets.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_setalgebra_subtracting(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("members", Array(s.subtracting([2, 3, 13, 20])))
}
