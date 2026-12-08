// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of the description of endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_description_end_index(_ r: Recorder) {
    let s: IndexSet = [0, 1, 5]
    r.record("description", s.endIndex.description)
}
