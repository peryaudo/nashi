// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property output is an optional of the output type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_output(_ r: Recorder) {
    let read: (Optional<String>.Publisher) -> String? = { $0.output }
    _ = read
    r.record("compiles", true)
}
