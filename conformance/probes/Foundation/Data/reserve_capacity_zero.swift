// SPDX-License-Identifier: Apache-2.0
// Boundary: reserving 0, less than the count.
import Foundation
import ProbeKit

func probe_Foundation_Data_reserve_capacity_zero(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.reserveCapacity(0)
    r.record("bytes", Array(d))
}
