// SPDX-License-Identifier: Apache-2.0
// init(capacity:) sets the count to 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_capacity_count_zero(_ r: Recorder) {
    let d = Data(capacity: 16)
    r.record("count", d.count)
    r.record("bytes", Array(d))
}
