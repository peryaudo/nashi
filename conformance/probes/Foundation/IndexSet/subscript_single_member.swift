// SPDX-License-Identifier: Apache-2.0
// Subscripting a set of one member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_subscript_single_member(_ r: Recorder) {
    let s = IndexSet(integer: 77)
    r.record("element", s[s.startIndex])
}
