// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive(_:) is mutating and takes an element.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Recording_receive_input(_ r: Recorder) {
    struct Failed: Error {}
    let receive: (inout Record<Int, Failed>.Recording, Int) -> Void = { $0.receive($1) }
    _ = receive
    r.record("compiles", true)
}
