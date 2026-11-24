// SPDX-License-Identifier: Apache-2.0
// remove(_:) of a present member: what it returns and what is left.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_existing_member(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let removed = s.remove(7)
    r.record("returned", removed)
    r.record("members", Array(s))
}
