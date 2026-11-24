// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) with a closed range includes its upper bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_generic_closed(_ r: Recorder) {
    var s: IndexSet = [1]
    s.insert(integersIn: 5...8)
    r.record("members", Array(s))
}
