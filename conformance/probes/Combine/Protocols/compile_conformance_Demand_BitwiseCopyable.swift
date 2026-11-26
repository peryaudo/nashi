// SPDX-License-Identifier: Apache-2.0
// Compile probe: Subscribers.Demand is BitwiseCopyable.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_conformance_Demand_BitwiseCopyable(_ r: Recorder) {
    func need<T: BitwiseCopyable>(_: T.Type) {}
    need(Subscribers.Demand.self)
    r.record("compiles", true)
}
