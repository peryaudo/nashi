// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the indexes of an empty slice taken in the middle.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_empty_start_index(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[3..<3]
    r.record("count", s.count)
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
}
