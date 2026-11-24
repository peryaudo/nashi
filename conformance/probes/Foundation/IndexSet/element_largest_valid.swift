// SPDX-License-Identifier: Apache-2.0
// Int.max - 1, the largest valid value, is an ordinary member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_element_largest_valid(_ r: Recorder) {
    let top = Int.max - 1
    let s = IndexSet(integer: top)
    r.record("count", s.count)
    r.record("isTop", s.first == top)
    r.record("contains", s.contains(top))
    r.record("containsBelow", s.contains(top - 1))
}
