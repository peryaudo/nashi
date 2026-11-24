// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a slice keeps the indexes of its parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_slice_indexes_kept(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[2..<5]
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("count", s.count)
}
