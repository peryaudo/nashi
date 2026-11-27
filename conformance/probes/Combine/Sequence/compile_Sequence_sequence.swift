// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property sequence has the type of the sequence.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_sequence(_ r: Recorder) {
    let read: (Publishers.Sequence<Set<String>, Never>) -> Set<String> = { $0.sequence }
    _ = read
    r.record("compiles", true)
}
