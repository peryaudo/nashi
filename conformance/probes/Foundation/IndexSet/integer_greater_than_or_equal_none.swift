// SPDX-License-Identifier: Apache-2.0
// integerGreaterThanOrEqualTo is nil past the last member and on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_or_equal_none(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("past", s.integerGreaterThanOrEqualTo(14))
    r.record("last", s.integerGreaterThanOrEqualTo(13))
    r.record("emptySet", IndexSet().integerGreaterThanOrEqualTo(0))
}
