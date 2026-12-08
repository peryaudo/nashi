// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of an index's description in a set of one range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_description_single_range(_ r: Recorder) {
    let s: IndexSet = [3, 4, 5]
    r.record("description", s.index(after: s.startIndex).description)
}
