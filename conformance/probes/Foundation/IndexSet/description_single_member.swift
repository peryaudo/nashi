// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of description for a set of one member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_description_single_member(_ r: Recorder) {
    r.record("description", IndexSet(integer: 5).description)
}
