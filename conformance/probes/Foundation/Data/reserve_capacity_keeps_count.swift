// SPDX-License-Identifier: Apache-2.0
// reserveCapacity(_:) changes neither count nor bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_reserve_capacity_keeps_count(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.reserveCapacity(1000)
    r.record("count", d.count)
    r.record("bytes", Array(d))
}
