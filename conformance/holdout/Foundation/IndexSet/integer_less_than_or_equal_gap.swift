// SPDX-License-Identifier: Apache-2.0
// integerLessThanOrEqualTo of a non-member is the previous member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_less_than_or_equal_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("gap", s.integerLessThanOrEqualTo(6))
    r.record("past", s.integerLessThanOrEqualTo(100))
}
