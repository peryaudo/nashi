// SPDX-License-Identifier: Apache-2.0
// The generic subscript with a closed range over Int64.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_int64_bound(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[Int64(2)...Int64(4)]
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
