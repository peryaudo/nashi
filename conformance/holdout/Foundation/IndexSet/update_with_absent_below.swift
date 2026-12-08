// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what update(with:) returns for an integer below every member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_update_with_absent_below(_ r: Recorder) {
    var s: IndexSet = [4, 9]
    let returned = s.update(with: 0)
    r.record("returned", returned)
    r.record("members", Array(s))
}
