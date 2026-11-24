// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of an index's description inside a later range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_description_middle(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var i = s.startIndex
    for _ in 0..<5 { i = s.index(after: i) }
    r.record("element", s[i])
    r.record("description", i.description)
}
