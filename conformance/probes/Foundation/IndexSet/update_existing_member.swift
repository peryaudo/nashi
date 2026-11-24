// SPDX-License-Identifier: Apache-2.0
// update(with:) of a present member: what it returns and that the set is unchanged.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_update_existing_member(_ r: Recorder) {
    var s: IndexSet = [1, 2]
    let old = s.update(with: 2)
    r.record("returned", old)
    r.record("members", Array(s))
}
