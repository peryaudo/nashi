// SPDX-License-Identifier: Apache-2.0
// Empty publishers made by the two initializers are equal when their completeImmediately values are.
import Combine
import ProbeKit

func probe_Combine_Sink_empty_equal_across_initializers(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let plain = Empty<Int, Failed>(completeImmediately: false)
    r.record("same flag", plain == Empty(completeImmediately: false, outputType: Int.self, failureType: Failed.self))
    r.record("other flag", plain == Empty(completeImmediately: !false, outputType: Int.self, failureType: Failed.self))
}
