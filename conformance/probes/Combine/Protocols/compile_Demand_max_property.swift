// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property max is an optional Int.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_max_property(_ r: Recorder) {
    let read: (Subscribers.Demand) -> Int? = { $0.max }
    _ = read
    r.record("compiles", true)
}
