// SPDX-License-Identifier: Apache-2.0
// Elements are plain Int values.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_element_is_int(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let e: IndexSet.Element = s[s.startIndex]
    let sum: Int = s.reduce(0, +)
    r.record("first", e)
    r.record("sum", sum)
}
