// SPDX-License-Identifier: Apache-2.0
// A range without a lower bound, applied to a slice, starts at the slice's start.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_partial_up_to_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[2..<6]
    let t = s[..<4]
    r.record("bytes", Array(t))
    r.record("startIndex", t.startIndex)
}
