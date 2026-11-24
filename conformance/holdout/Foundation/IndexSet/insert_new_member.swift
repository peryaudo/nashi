// SPDX-License-Identifier: Apache-2.0
// insert of a new member reports it as inserted.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_new_member(_ r: Recorder) {
    var s: IndexSet = [1, 2]
    let result = s.insert(5)
    r.record("inserted", result.inserted)
    r.record("memberAfterInsert", result.memberAfterInsert)
    r.record("members", Array(s))
}
