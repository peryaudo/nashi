// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(from:) takes a decoder and throws.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_init_from(_ r: Recorder) {
    let function: (any Decoder) throws -> Subscribers.Demand = Subscribers.Demand.init(from:)
    _ = function
    r.record("compiles", true)
}
