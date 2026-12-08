// SPDX-License-Identifier: Apache-2.0
// Reverse traversal as a bidirectional collection, across a gap.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_collection_reversed_two_ranges(_ r: Recorder) {
    let s: IndexSet = [0, 5, 6]
    r.record("reversed", Array(s.reversed()))
}
