// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: where a range without an upper bound ends.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_generic_partial_from(_ r: Recorder) {
    let s = IndexSet(integersIn: (Int.max - 4)...)
    r.record("count", s.count)
    r.record("lastIsMaxMinusOne", s.last == Int.max - 1)
    r.record("firstIsLowerBound", s.first == Int.max - 4)
}
