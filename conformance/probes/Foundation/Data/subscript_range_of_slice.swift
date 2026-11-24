// SPDX-License-Identifier: Apache-2.0
// A range subscript of a slice uses the parent's indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_of_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[1..<6]
    r.record("bytes", Array(s[3..<5]))
}
