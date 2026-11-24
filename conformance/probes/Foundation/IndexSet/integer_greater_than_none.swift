// SPDX-License-Identifier: Apache-2.0
// integerGreaterThan is nil at the last member, past it, and on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_none(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("last", s.integerGreaterThan(13))
    r.record("past", s.integerGreaterThan(50))
    r.record("emptySet", IndexSet().integerGreaterThan(0))
}
