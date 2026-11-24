// SPDX-License-Identifier: Apache-2.0
// A very large range is held without enumerating it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_range_huge(_ r: Recorder) {
    let s = IndexSet(integersIn: 5..<4_000_000_000_000)
    r.record("count", s.count)
    r.record("last", s.last)
    r.record("rangeCount", s.rangeView.count)
}
