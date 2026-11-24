// SPDX-License-Identifier: Apache-2.0
// Boundary: a count of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_count_zero(_ r: Recorder) {
    let d = Data(count: 0)
    r.record("count", d.count)
    r.record("isEmpty", d.isEmpty)
}
