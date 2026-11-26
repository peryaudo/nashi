// SPDX-License-Identifier: Apache-2.0
// Two Fail publishers are equal when their errors are.
// The public set observes the same behavior with other inputs in fail_equal.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_equal_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case low
        case high
    }
    r.record("same", Fail<String, Oops>(error: .high) == Fail<String, Oops>(error: .high))
    r.record("different", Fail<String, Oops>(error: .high) == Fail<String, Oops>(error: .low))
    r.record("across initializers", Fail<String, Oops>(error: .high) == Fail(outputType: String.self, failure: Oops.high))
}
