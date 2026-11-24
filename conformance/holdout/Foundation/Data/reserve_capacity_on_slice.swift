// SPDX-License-Identifier: Apache-2.0
// reserveCapacity(_:) on a slice keeps its indexes and bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_reserve_capacity_on_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[2..<4]
    s.reserveCapacity(100)
    r.record("startIndex", s.startIndex)
    r.record("endIndex", s.endIndex)
    r.record("bytes", Array(s))
}
