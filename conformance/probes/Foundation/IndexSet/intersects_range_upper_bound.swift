// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) does not count the upper bound of a half-open range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_range_upper_bound(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("endsAtMember", s.intersects(integersIn: 5..<7))
    r.record("includesMember", s.intersects(integersIn: 5..<8))
}
