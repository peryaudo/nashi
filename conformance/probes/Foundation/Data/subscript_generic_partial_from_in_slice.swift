// SPDX-License-Identifier: Apache-2.0
// Interaction: a range without an upper bound, applied to a slice, ends at the slice's end.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_partial_from_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[1..<5]
    let t = s[3...]
    r.record("bytes", Array(t))
    r.record("endIndex", t.endIndex)
}
