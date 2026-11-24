// SPDX-License-Identifier: Apache-2.0
// append(contentsOf:) with a sequence, on a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_sequence_to_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    var s = d[1..<3]
    s.append(contentsOf: stride(from: UInt8(10), to: 40, by: 10))
    r.record("startIndex", s.startIndex)
    r.record("slice", Array(s))
}
