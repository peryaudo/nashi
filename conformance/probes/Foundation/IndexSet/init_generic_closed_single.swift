// SPDX-License-Identifier: Apache-2.0
// A closed range of one value gives a set of one member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_generic_closed_single(_ r: Recorder) {
    let s = IndexSet(integersIn: 3...3)
    r.record("members", Array(s))
}
