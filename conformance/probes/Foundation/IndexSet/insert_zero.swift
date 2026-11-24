// SPDX-License-Identifier: Apache-2.0
// insert of zero puts it first.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_zero(_ r: Recorder) {
    var s: IndexSet = [3]
    let result = s.insert(0)
    r.record("inserted", result.inserted)
    r.record("members", Array(s))
}
