// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of debugDescription.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_debug_description_two_ranges(_ r: Recorder) {
    let s: IndexSet = [0, 1, 2, 10]
    r.record("debugDescription", s.debugDescription)
}
