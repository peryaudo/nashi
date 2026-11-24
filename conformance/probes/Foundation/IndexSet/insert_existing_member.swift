// SPDX-License-Identifier: Apache-2.0
// insert of a present member reports it as not inserted.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_existing_member(_ r: Recorder) {
    var s: IndexSet = [1, 2]
    let result = s.insert(2)
    r.record("inserted", result.inserted)
    r.record("memberAfterInsert", result.memberAfterInsert)
    r.record("members", Array(s))
}
