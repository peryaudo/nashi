// SPDX-License-Identifier: Apache-2.0
// integerLessThanOrEqualTo of a member is that member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_less_than_or_equal_member(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("member", s.integerLessThanOrEqualTo(8))
    r.record("last", s.integerLessThanOrEqualTo(13))
}
