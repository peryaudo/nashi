// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator * with the type (Subscribers.Demand, Int) -> Subscribers.Demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_times_int(_ r: Recorder) {
    let function: (Subscribers.Demand, Int) -> Subscribers.Demand = (*)
    _ = function
    r.record("compiles", true)
}
