// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text that describes the mirror's first child for a set
// of one member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_mirror_single_member_child_text(_ r: Recorder) {
    let value = Mirror(reflecting: IndexSet(integer: 5)).children.first?.value
    r.record("text", value.map { String(describing: $0) })
}
