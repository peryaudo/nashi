// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(completion:) takes a completion that cannot fail.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_receive_completion(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let completion: (Assign) -> (Subscribers.Completion<Never>) -> Void = Assign.receive(completion:)
    _ = completion
    r.record("compiles", true)
}
