// SPDX-License-Identifier: Apache-2.0
// Appending a slice to a slice of another buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_slice_to_slice(_ r: Recorder) {
    let a = Data([1, 2, 3, 4])
    let b = Data([5, 6, 7, 8])
    var s = a[2...]
    s.append(b[..<2])
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("slice", Array(s))
}
