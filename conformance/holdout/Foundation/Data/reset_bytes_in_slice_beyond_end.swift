// SPDX-License-Identifier: Apache-2.0
// A range that reaches past the end of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_in_slice_beyond_end(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[1..<3]
    s.resetBytes(in: 2..<5)
    r.record("slice", Array(s))
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
}
