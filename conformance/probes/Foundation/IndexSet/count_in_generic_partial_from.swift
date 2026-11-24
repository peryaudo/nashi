// SPDX-License-Identifier: Apache-2.0
// count(in:) with a range without an upper bound counts to the last member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_generic_partial_from(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("count", s.count(in: 7...))
    r.record("past", s.count(in: 14...))
}
