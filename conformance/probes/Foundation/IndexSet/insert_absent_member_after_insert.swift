// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the result of insert(_:) for an integer not yet present.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_absent_member_after_insert(_ r: Recorder) {
    var s: IndexSet = [10]
    let result = s.insert(20)
    r.record("inserted", result.inserted)
    r.record("memberAfterInsert", result.memberAfterInsert)
    r.record("members", Array(s))
}
