// SPDX-License-Identifier: Apache-2.0
// isEmpty is false for a set with members.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_is_empty_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("isEmpty", s.isEmpty)
}
