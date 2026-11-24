// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the first index of the copy.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_start_index(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d.subdata(in: 2..<5)
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
}
