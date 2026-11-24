// SPDX-License-Identifier: Apache-2.0
// intersects(integersIn:) is true when the range holds at least one member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersects_range_overlap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("spansGap", s.intersects(integersIn: 4..<8))
    r.record("oneMember", s.intersects(integersIn: 10..<14))
}
