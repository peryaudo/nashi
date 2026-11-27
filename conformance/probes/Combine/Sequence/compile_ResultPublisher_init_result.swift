// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes a result.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_init_result(_ r: Recorder) {
    struct Failed: Error {}
    let make: (Result<String, Failed>) -> Result<String, Failed>.Publisher = Result<String, Failed>.Publisher.init(_:)
    _ = make
    r.record("compiles", true)
}
