// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static property unlimited is a demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_unlimited(_ r: Recorder) {
    let read: () -> Subscribers.Demand = { Subscribers.Demand.unlimited }
    _ = read
    r.record("compiles", true)
}
