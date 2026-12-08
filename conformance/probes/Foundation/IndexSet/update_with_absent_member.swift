// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what update(with:) returns for an integer not yet present.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_update_with_absent_member(_ r: Recorder) {
    var s: IndexSet = [10, 11]
    let returned = s.update(with: 3)
    r.record("returned", returned)
    r.record("members", Array(s))
}
