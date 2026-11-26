// SPDX-License-Identifier: Apache-2.0
// Compile probe: the namespace Subscribers with its nested types Demand and Completion.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_type_Subscribers(_ r: Recorder) {
    let demand: Subscribers.Demand.Type = Subscribers.Demand.self
    let completion: Subscribers.Completion<Never>.Type = Subscribers.Completion<Never>.self
    _ = (demand, completion)
    r.record("compiles", true)
}
