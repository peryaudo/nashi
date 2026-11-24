// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty range gives an empty copy.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_empty_range(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let s = d.subdata(in: 2..<2)
    r.record("count", s.count)
    r.record("startIndex", s.startIndex)
}
