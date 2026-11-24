// SPDX-License-Identifier: Apache-2.0
// Indexes compare in the order of the members they refer to.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_comparable(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let a = s.startIndex
    let b = s.index(after: a)
    let c = s.index(before: s.endIndex)
    r.record("aLessB", a < b)
    r.record("bLessC", b < c)
    r.record("cLessA", c < a)
    r.record("maxIsC", max(a, b, c) == c)
    r.record("bEqualsB", b == s.index(after: s.startIndex))
}
