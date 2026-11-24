// SPDX-License-Identifier: Apache-2.0
// A set made from a closed range includes its upper bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_generic_closed_range(_ r: Recorder) {
    let s = IndexSet(integersIn: 2...5)
    r.record("members", Array(s))
}
