// SPDX-License-Identifier: Apache-2.0
// Compile probe: encode(to:) takes an encoder and throws.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Demand_encode(_ r: Recorder) {
    let function: (Subscribers.Demand) -> (any Encoder) throws -> Void = Subscribers.Demand.encode(to:)
    _ = function
    r.record("compiles", true)
}
