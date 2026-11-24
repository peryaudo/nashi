// SPDX-License-Identifier: Apache-2.0
// A range that reaches past the end of a slice: its bytes and indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_in_slice_past_end(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6, 7, 8])
    var s = d[4..<6]
    s.resetBytes(in: 5..<9)
    r.record("slice", Array(s))
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
}
