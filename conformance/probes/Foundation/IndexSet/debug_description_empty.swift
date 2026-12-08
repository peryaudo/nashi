// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of debugDescription of an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_debug_description_empty(_ r: Recorder) {
    r.record("debugDescription", IndexSet().debugDescription)
}
