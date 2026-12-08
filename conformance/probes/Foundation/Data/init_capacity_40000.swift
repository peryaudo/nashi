// SPDX-License-Identifier: Apache-2.0
// Boundary: a capacity of 40000 bytes, above four memory pages, gives an empty value.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_capacity_40000(_ r: Recorder) {
    let d = Data(capacity: 40_000)
    r.record("count", d.count)
    r.record("isEmpty", d.isEmpty)
}
