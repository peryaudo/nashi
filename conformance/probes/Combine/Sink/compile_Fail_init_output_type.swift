// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(outputType:failure:) takes the output type and the failure.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Fail_init_output_type(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let make: (Int.Type, Failed) -> Fail<Int, Failed> = Fail<Int, Failed>.init(outputType:failure:)
    _ = make
    r.record("compiles", true)
}
