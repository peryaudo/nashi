// SPDX-License-Identifier: Apache-2.0
// integerLessThan of a member is the previous member, across a gap too.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_less_than_member(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("inRun", s.integerLessThan(3))
    r.record("acrossGap", s.integerLessThan(7))
}
