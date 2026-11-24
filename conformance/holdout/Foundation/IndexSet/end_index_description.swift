// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of an index's description, at the end.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_end_index_description(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("description", s.endIndex.description)
}
