// SPDX-License-Identifier: Apache-2.0
// Boundary: a count of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_repeating_zero_count(_ r: Recorder) {
    let d = Data(repeating: 0xAB, count: 0)
    r.record("count", d.count)
    r.record("equalsEmpty", d == Data())
}
