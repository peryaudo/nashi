// SPDX-License-Identifier: Apache-2.0
// The error property is the error Fail was made with, by either initializer.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_error_property(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    r.record("init(error:)", Fail<Int, Failed>(error: Failed(code: 8)).error.code)
    r.record("init(outputType:failure:)", Fail(outputType: String.self, failure: Failed(code: 9)).error.code)
}
