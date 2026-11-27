// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes a failure.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_init_failure(_ r: Recorder) {
    struct Failed: Error {}
    let make: (Failed) -> Result<String, Failed>.Publisher = Result<String, Failed>.Publisher.init(_:)
    _ = make
    r.record("compiles", true)
}
