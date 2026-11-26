// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator -= with the type (inout Subscribers.Demand, Int) -> Void.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_minus_assign_int(_ r: Recorder) {
    let function: (inout Subscribers.Demand, Int) -> Void = (-=)
    _ = function
    r.record("compiles", true)
}
