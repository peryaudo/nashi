// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with a sequence, on a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_sequence_slice_target(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[3...]
    s.append(contentsOf: UInt8(6)...UInt8(7))
    r.record("startIndex", s.startIndex)
    r.record("slice", Array(s))
}
