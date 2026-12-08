// SPDX-License-Identifier: Apache-2.0
// A range of about 3 * 10^12 integers is held as one range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_range_large(_ r: Recorder) {
    let s = IndexSet(integersIn: 0..<3_000_000_000_000)
    r.record("count", s.count)
    r.record("last", s.last)
    r.record("rangeCount", s.rangeView.count)
}
