// SPDX-License-Identifier: Apache-2.0
// update(with:) of a new member: what it returns and that the member is added.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_update_new_member(_ r: Recorder) {
    var s: IndexSet = [1, 2]
    let old = s.update(with: 5)
    r.record("returned", old)
    r.record("members", Array(s))
}
