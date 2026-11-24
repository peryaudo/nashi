// SPDX-License-Identifier: Apache-2.0
// A range that starts at zero is accepted.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_range_from_zero(_ r: Recorder) {
    let s = IndexSet(integersIn: 0..<3)
    r.record("members", Array(s))
    r.record("first", s.first)
}
