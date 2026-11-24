// SPDX-License-Identifier: Apache-2.0
// Sequence min and max agree with first and last.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_collection_min_max(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("min", s.min())
    r.record("max", s.max())
    r.record("first", s.first)
    r.record("last", s.last)
}
