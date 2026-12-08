// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of debugDescription of one member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_debug_description_single_member(_ r: Recorder) {
    r.record("debugDescription", IndexSet(integer: 7).debugDescription)
}
