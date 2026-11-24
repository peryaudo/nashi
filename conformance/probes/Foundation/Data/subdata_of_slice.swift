// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: subdata(in:) on a slice takes the slice's indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_of_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[2...].subdata(in: 3..<5)
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
