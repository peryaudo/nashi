// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property result is a result of the output and the failure type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_result(_ r: Recorder) {
    struct Failed: Error {}
    let read: (Result<String, Failed>.Publisher) -> Result<String, Failed> = { $0.result }
    _ = read
    r.record("compiles", true)
}
