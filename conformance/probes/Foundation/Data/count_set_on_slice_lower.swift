// SPDX-License-Identifier: Apache-2.0
// The indexes and bytes of a slice whose count is set lower.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_on_slice_lower(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6, 7])
    var s = d[3..<7]
    s.count = 1
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("bytes", Array(s))
}
