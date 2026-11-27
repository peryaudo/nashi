// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(completion:) is mutating and takes a completion.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_receive_completion(_ r: Recorder) {
    struct Failed: Error {}
    let receive: (inout Record<Int, Failed>.Recording, Subscribers.Completion<Failed>) -> Void = { $0.receive(completion: $1) }
    _ = receive
    r.record("compiles", true)
}
