// SPDX-License-Identifier: Apache-2.0
// The element at startIndex is the smallest member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_subscript_start(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("element", s[s.startIndex])
}
