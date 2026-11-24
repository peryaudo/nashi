// SPDX-License-Identifier: Apache-2.0
// integerLessThan is nil at the first member, at zero, and on an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_less_than_none(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("first", s.integerLessThan(1))
    r.record("zero", s.integerLessThan(0))
    r.record("emptySet", IndexSet().integerLessThan(10))
}
