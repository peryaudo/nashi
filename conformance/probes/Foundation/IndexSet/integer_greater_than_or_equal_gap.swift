// SPDX-License-Identifier: Apache-2.0
// integerGreaterThanOrEqualTo of a non-member is the next member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_or_equal_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("gap", s.integerGreaterThanOrEqualTo(5))
    r.record("zero", s.integerGreaterThanOrEqualTo(0))
}
