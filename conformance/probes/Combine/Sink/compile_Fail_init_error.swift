// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(error:) takes the failure.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Fail_init_error(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let make: (Failed) -> Fail<Int, Failed> = Fail<Int, Failed>.init(error:)
    _ = make
    r.record("compiles", true)
}
