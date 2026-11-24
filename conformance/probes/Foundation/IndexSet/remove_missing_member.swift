// SPDX-License-Identifier: Apache-2.0
// remove(_:) of an absent integer: what it returns and that the set is unchanged.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_missing_member(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let removed = s.remove(5)
    r.record("returned", removed)
    r.record("members", Array(s))
}
