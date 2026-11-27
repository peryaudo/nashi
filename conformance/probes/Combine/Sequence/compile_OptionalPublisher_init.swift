// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes an optional of the output.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_init(_ r: Recorder) {
    let make: (String?) -> Optional<String>.Publisher = Optional<String>.Publisher.init(_:)
    _ = make
    r.record("compiles", true)
}
