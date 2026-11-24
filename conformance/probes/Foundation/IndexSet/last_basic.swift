// SPDX-License-Identifier: Apache-2.0
// last is the largest member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_last_basic(_ r: Recorder) {
    let s: IndexSet = [9, 4, 6]
    r.record("last", s.last)
}
