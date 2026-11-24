// SPDX-License-Identifier: Apache-2.0
// index(after:) from the first index of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_after_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[2...]
    r.record("index", s.index(after: s.startIndex))
}
