// SPDX-License-Identifier: Apache-2.0
// A capacity above four memory pages still gives a count of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_capacity_large(_ r: Recorder) {
    let d = Data(capacity: 100_000)
    r.record("count", d.count)
    r.record("isEmpty", d.isEmpty)
}
