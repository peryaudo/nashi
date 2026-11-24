// SPDX-License-Identifier: Apache-2.0
// A set made from an empty RangeSet is empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_rangeset_empty(_ r: Recorder) {
    let s = IndexSet(integersIn: RangeSet<Int>())
    r.record("isNil", s == nil)
    r.record("isEmpty", s?.isEmpty)
}
