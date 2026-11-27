// SPDX-License-Identifier: Apache-2.0
// Compile probe: every optional has the property publisher, of type Optional.Publisher.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Optional_publisher_property(_ r: Recorder) {
    let read: (Int?) -> Optional<Int>.Publisher = { $0.publisher }
    _ = read
    r.record("compiles", true)
}
