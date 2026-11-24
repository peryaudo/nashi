// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of description for a set with several runs.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_description_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("description", s.description)
}
