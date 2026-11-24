// SPDX-License-Identifier: Apache-2.0
// The indexes of a slice of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_slice_of_slice_indexes(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6, 7, 8])
    let s = d[2..<7][4..<6]
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("bytes", Array(s))
}
