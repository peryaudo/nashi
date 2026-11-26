// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator - with the type (Subscribers.Demand, Subscribers.Demand) -> Subscribers.Demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_minus_demand(_ r: Recorder) {
    let function: (Subscribers.Demand, Subscribers.Demand) -> Subscribers.Demand = (-)
    _ = function
    r.record("compiles", true)
}
