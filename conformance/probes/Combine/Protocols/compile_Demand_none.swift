// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static property none is a demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_none(_ r: Recorder) {
    let read: () -> Subscribers.Demand = { Subscribers.Demand.none }
    _ = read
    r.record("compiles", true)
}
