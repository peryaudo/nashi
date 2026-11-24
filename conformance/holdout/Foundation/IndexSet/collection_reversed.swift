// SPDX-License-Identifier: Apache-2.0
// Reverse traversal as a bidirectional collection.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_collection_reversed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("reversed", Array(s.reversed()))
}
