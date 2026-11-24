// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of description for an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_description_empty(_ r: Recorder) {
    r.record("description", IndexSet().description)
}
