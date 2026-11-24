// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of debugDescription.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_debug_description_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("debugDescription", s.debugDescription)
}
