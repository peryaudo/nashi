// SPDX-License-Identifier: Apache-2.0
// index(before:) from the end index of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_before_end_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[..<3]
    r.record("index", s.index(before: s.endIndex))
}
