// SPDX-License-Identifier: Apache-2.0
// integerLessThanOrEqualTo is nil below the first member and on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_less_than_or_equal_none(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("zero", s.integerLessThanOrEqualTo(0))
    r.record("emptySet", IndexSet().integerLessThanOrEqualTo(5))
}
