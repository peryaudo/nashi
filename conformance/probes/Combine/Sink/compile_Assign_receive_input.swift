// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(_:) takes the input and returns a demand.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_receive_input(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let value: (Assign) -> (Int) -> Subscribers.Demand = Assign.receive(_:)
    _ = value
    r.record("compiles", true)
}
