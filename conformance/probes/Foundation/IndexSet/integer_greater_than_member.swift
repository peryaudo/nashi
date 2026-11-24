// SPDX-License-Identifier: Apache-2.0
// integerGreaterThan of a member is the next member, across a gap too.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_member(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("inRun", s.integerGreaterThan(2))
    r.record("acrossGap", s.integerGreaterThan(4))
}
