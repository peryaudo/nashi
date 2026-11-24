// SPDX-License-Identifier: Apache-2.0
// integerGreaterThan of an integer in a gap or below the first member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_non_member(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("gap", s.integerGreaterThan(5))
    r.record("belowFirst", s.integerGreaterThan(0))
}
