// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the indexes and bytes of a slice whose count is set higher.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_on_slice_grow(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[2..<4]
    s.count = 4
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("bytes", Array(s))
    r.record("parent", Array(d))
}
