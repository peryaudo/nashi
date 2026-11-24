// SPDX-License-Identifier: Apache-2.0
// first is the smallest member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_first_basic(_ r: Recorder) {
    let s: IndexSet = [9, 4, 6]
    r.record("first", s.first)
}
