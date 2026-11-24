// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) with ranges without a lower bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_generic_partial_up_to(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("upTo1", s.intersects(integersIn: ..<1))
    r.record("through1", s.intersects(integersIn: ...1))
}
