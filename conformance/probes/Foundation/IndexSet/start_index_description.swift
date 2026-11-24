// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of an index's description, at the start.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_start_index_description(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("description", s.startIndex.description)
}
