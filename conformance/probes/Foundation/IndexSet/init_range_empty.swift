// SPDX-License-Identifier: Apache-2.0
// A set made from an empty range is empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_range_empty(_ r: Recorder) {
    let s = IndexSet(integersIn: 3..<3)
    r.record("isEmpty", s.isEmpty)
    r.record("count", s.count)
    r.record("equalsInit", s == IndexSet())
}
