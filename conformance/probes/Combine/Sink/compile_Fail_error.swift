// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property error has the failure type.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Fail_error(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let read: (Fail<Int, Failed>) -> Failed = { $0.error }
    _ = read
    r.record("compiles", true)
}
