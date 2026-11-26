// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static function max(_:) takes an Int and returns a demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_max_function(_ r: Recorder) {
    let function: (Int) -> Subscribers.Demand = Subscribers.Demand.max(_:)
    _ = function
    r.record("compiles", true)
}
