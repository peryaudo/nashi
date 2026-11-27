// SPDX-License-Identifier: Apache-2.0
// Compile probe: every result has the property publisher, of type Result.Publisher.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Result_publisher_property(_ r: Recorder) {
    struct Failed: Error {}
    let read: (Result<Int, Failed>) -> Result<Int, Failed>.Publisher = { $0.publisher }
    _ = read
    r.record("compiles", true)
}
