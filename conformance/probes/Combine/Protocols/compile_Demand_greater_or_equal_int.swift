// SPDX-License-Identifier: Apache-2.0
// Compile probe: the operator >= with the type (Subscribers.Demand, Int) -> Bool.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_greater_or_equal_int(_ r: Recorder) {
    let function: (Subscribers.Demand, Int) -> Bool = (>=)
    _ = function
    r.record("compiles", true)
}
