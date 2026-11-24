// SPDX-License-Identifier: Apache-2.0
// Zero, the smallest valid value, is an ordinary member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_element_zero(_ r: Recorder) {
    let s = IndexSet(integer: 0)
    r.record("members", Array(s))
    r.record("containsZero", s.contains(0))
    r.record("first", s.first)
}
