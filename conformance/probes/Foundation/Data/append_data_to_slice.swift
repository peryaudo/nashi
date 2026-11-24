// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the indexes of a slice after an append, and its parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_to_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[1..<3]
    s.append(Data([9, 9]))
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
