// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: resetBytes(in:) on a slice takes the slice's indexes and leaves the parent.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[2..<6]
    s.resetBytes(in: 3..<5)
    r.record("slice", Array(s))
    r.record("startIndex", s.startIndex)
    r.record("parent", Array(d))
}
