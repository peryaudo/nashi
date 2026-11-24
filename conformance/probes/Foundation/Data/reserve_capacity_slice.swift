// SPDX-License-Identifier: Apache-2.0
// reserveCapacity(_:) on a slice keeps its indexes and bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_reserve_capacity_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var s = d[3...]
    s.reserveCapacity(50)
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("bytes", Array(s))
}
