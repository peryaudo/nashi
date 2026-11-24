// SPDX-License-Identifier: Apache-2.0
// subdata(in:) for the whole of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_of_slice_whole(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let slice = d[1..<5]
    let s = slice.subdata(in: slice.startIndex..<slice.endIndex)
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
