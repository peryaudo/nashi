// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of the description of an empty set's startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_description_empty_start(_ r: Recorder) {
    r.record("description", IndexSet().startIndex.description)
}
