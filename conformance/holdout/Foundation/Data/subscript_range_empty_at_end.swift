// SPDX-License-Identifier: Apache-2.0
// The indexes of an empty slice taken at the end.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_empty_at_end(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[5..<5]
    r.record("count", s.count)
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
}
