// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator -= with the type (inout Subscribers.Demand, Subscribers.Demand) -> Void.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_minus_assign_demand(_ r: Recorder) {
    let function: (inout Subscribers.Demand, Subscribers.Demand) -> Void = (-=)
    _ = function
    r.record("compiles", true)
}
