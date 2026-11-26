// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator <= with the type (Subscribers.Demand, Subscribers.Demand) -> Bool.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_less_or_equal_demand(_ r: Recorder) {
    let function: (Subscribers.Demand, Subscribers.Demand) -> Bool = (<=)
    _ = function
    r.record("compiles", true)
}
