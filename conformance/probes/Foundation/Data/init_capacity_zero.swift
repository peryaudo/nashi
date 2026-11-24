// SPDX-License-Identifier: Apache-2.0
// Boundary: a capacity of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_capacity_zero(_ r: Recorder) {
    let d = Data(capacity: 0)
    r.record("count", d.count)
    r.record("equalsEmpty", d == Data())
}
