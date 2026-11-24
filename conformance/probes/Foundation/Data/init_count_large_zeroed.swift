// SPDX-License-Identifier: Apache-2.0
// A count of 1,000: every byte is zero.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_count_large_zeroed(_ r: Recorder) {
    let d = Data(count: 1000)
    r.record("count", d.count)
    r.record("allZero", d.allSatisfy { $0 == 0 })
}
