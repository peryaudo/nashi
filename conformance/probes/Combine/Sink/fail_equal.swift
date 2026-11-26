// SPDX-License-Identifier: Apache-2.0
// Two Fail publishers are equal when their errors are.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_equal(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    r.record("same", Fail<Int, Failed>(error: Failed(code: 1)) == Fail<Int, Failed>(error: Failed(code: 1)))
    r.record("different", Fail<Int, Failed>(error: Failed(code: 1)) == Fail<Int, Failed>(error: Failed(code: 2)))
    r.record("across initializers", Fail<Int, Failed>(error: Failed(code: 1)) == Fail(outputType: Int.self, failure: Failed(code: 1)))
}
