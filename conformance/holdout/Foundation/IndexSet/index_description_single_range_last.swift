// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of the last index's description in a set of one range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_description_single_range_last(_ r: Recorder) {
    let s = IndexSet(integersIn: 20..<23)
    r.record("description", s.index(before: s.endIndex).description)
}
