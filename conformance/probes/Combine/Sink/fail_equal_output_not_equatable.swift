// SPDX-License-Identifier: Apache-2.0
// Fail publishers are compared by their errors also when the output is not equatable.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_equal_output_not_equatable(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case low
        case high
    }
    struct Plain {}
    r.record("same", Fail<Plain, Oops>(error: .low) == Fail<Plain, Oops>(error: .low))
    r.record("different", Fail<Plain, Oops>(error: .low) == Fail<Plain, Oops>(error: .high))
}
